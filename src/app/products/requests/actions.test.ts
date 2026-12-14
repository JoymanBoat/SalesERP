import { randomUUID } from "node:crypto";
import { MembershipRole, PrismaClient, ProductApprovalRequestStatus, ProductApprovalRequestType, Prisma } from "@prisma/client";
import { PrismaPg } from "@prisma/adapter-pg";
import { afterAll, beforeAll, beforeEach, describe, expect, it, vi } from "vitest";

const mocks = vi.hoisted(() => ({
  workspace: vi.fn(),
  client: null as PrismaClient | null,
}));

vi.mock("@/lib/prisma", () => ({ get prisma() { return mocks.client; } }));
vi.mock("@/lib/workspace", () => ({ getMutationWorkspace: mocks.workspace }));
vi.mock("next/cache", () => ({ revalidatePath: vi.fn() }));

import {
  submitProductRequest,
  submitStockRequest,
  approveProductRequest,
  rejectProductRequest,
} from "./actions";

const url = process.env.PRODUCT_APPROVAL_TEST_DATABASE_URL;
const previous = { status: "idle" as const, message: "" };

describe.skipIf(!url)("Product Approval Request Integration Tests", () => {
  let prisma: PrismaClient;
  let organizationId: string;
  let storeId: string;
  let salesPersonId: string;
  let salesPersonMembershipId: string;
  let managerId: string;
  let managerMembershipId: string;
  let ownerId: string;
  let ownerMembershipId: string;
  let productId: string;
  let variantId: string;

  beforeAll(async () => {
    if (!url || new URL(url).pathname !== "/product_approval_check" || new URL(url).hostname !== "127.0.0.1") {
      throw new Error(
        "Product approval integration tests require the dedicated local product_approval_check database."
      );
    }
    prisma = new PrismaClient({ adapter: new PrismaPg({ connectionString: url }) });
    mocks.client = prisma;

    // Create users
    const salesPerson = await prisma.user.create({
      data: {
        email: `salesperson-${randomUUID()}@test.local`,
        passwordHash: "test",
      },
    });
    salesPersonId = salesPerson.id;

    const manager = await prisma.user.create({
      data: {
        email: `manager-${randomUUID()}@test.local`,
        passwordHash: "test",
      },
    });
    managerId = manager.id;

    const owner = await prisma.user.create({
      data: {
        email: `owner-${randomUUID()}@test.local`,
        passwordHash: "test",
      },
    });
    ownerId = owner.id;

    // Create organization
    const organization = await prisma.organization.create({
      data: {
        name: `Product Approval Test Org ${randomUUID()}`,
        slug: randomUUID(),
      },
    });
    organizationId = organization.id;

    // Create store
    const store = await prisma.store.create({
      data: {
        organizationId,
        name: "Test Store",
        code: "TS",
        type: "SHOP",
      },
    });
    storeId = store.id;

    // Create memberships
    const salesPersonMembership = await prisma.organizationMembership.create({
      data: {
        organizationId,
        userId: salesPersonId,
        role: MembershipRole.SALES_PERSON,
      },
    });
    salesPersonMembershipId = salesPersonMembership.id;

    const managerMembership = await prisma.organizationMembership.create({
      data: {
        organizationId,
        userId: managerId,
        role: MembershipRole.MANAGER,
      },
    });
    managerMembershipId = managerMembership.id;

    const ownerMembership = await prisma.organizationMembership.create({
      data: {
        organizationId,
        userId: ownerId,
        role: MembershipRole.OWNER,
      },
    });
    ownerMembershipId = ownerMembership.id;

    // Create a test product and variant for stock requests
    const product = await prisma.product.create({
      data: {
        organizationId,
        name: "Test Product",
      },
    });
    productId = product.id;

    const variant = await prisma.productVariant.create({
      data: {
        organizationId,
        productId,
        sku: "TEST-SKU",
        name: "Test Variant",
        unitPrice: 100,
        singleUnitPrice: 100,
      },
    });
    variantId = variant.id;

    // Create inventory level
    await prisma.inventoryLevel.create({
      data: {
        organizationId,
        storeId,
        variantId,
        quantity: 10,
      },
    });
  });

  beforeEach(async () => {
    // Clean up approval requests and audit logs before each test
    await prisma.productApprovalRequest.deleteMany({ where: { organizationId } });
    await prisma.auditLog.deleteMany({ where: { organizationId } });
    await prisma.inventoryMovement.deleteMany({ where: { organizationId } });
  });

  afterAll(async () => {
    if (!prisma) return;
    if (organizationId) {
      await prisma.productApprovalRequest.deleteMany({ where: { organizationId } });
      await prisma.inventoryLevel.deleteMany({ where: { organizationId } });
      await prisma.inventoryMovement.deleteMany({ where: { organizationId } });
      await prisma.productVariant.deleteMany({ where: { organizationId } });
      await prisma.product.deleteMany({ where: { organizationId } });
      await prisma.store.deleteMany({ where: { organizationId } });
      await prisma.auditLog.deleteMany({ where: { organizationId } });
      await prisma.organization.delete({ where: { id: organizationId } });
    }
    if (salesPersonId || managerId || ownerId) {
      await prisma.user.deleteMany({
        where: { id: { in: [salesPersonId, managerId, ownerId].filter(Boolean) } },
      });
    }
    await prisma.$disconnect();
  });

  describe("submitProductRequest", () => {
    it("should allow SALES_PERSON to submit product request", async () => {
      const formData = new FormData();
      formData.set("productName", "New Product");
      formData.set("productSku", "NEW-SKU-001");
      formData.set("baseUnitName", "Piece");
      formData.set("reason", "Customer requested this product");

      mocks.workspace.mockResolvedValueOnce({
        organization: { id: organizationId },
        membership: { userId: salesPersonId, role: MembershipRole.SALES_PERSON },
      });

      const result = await submitProductRequest(previous, formData);

      expect(result.status).toBe("success");
      expect(result.requestId).toBeDefined();

      const request = await prisma.productApprovalRequest.findUnique({
        where: { id: result.requestId! },
      });

      expect(request).toBeDefined();
      expect(request?.productName).toBe("New Product");
      expect(request?.productSku).toBe("NEW-SKU-001");
      expect(request?.status).toBe(ProductApprovalRequestStatus.PENDING);
      expect(request?.type).toBe(ProductApprovalRequestType.ADD_PRODUCT);
    });

    it("should reject product request from non-SALES_PERSON", async () => {
      const formData = new FormData();
      formData.set("productName", "New Product");
      formData.set("productSku", "NEW-SKU-002");
      formData.set("baseUnitName", "Piece");

      mocks.workspace.mockResolvedValueOnce({
        organization: { id: organizationId },
        membership: { userId: managerId, role: MembershipRole.MANAGER },
      });

      const result = await submitProductRequest(previous, formData);

      expect(result.status).toBe("error");
      expect(result.message).toContain("do not have permission");
    });

    it("should prevent duplicate SKU submission", async () => {
      // First submission
      const formData1 = new FormData();
      formData1.set("productName", "Product One");
      formData1.set("productSku", "DUP-SKU");
      formData1.set("baseUnitName", "Piece");

      mocks.workspace.mockResolvedValueOnce({
        organization: { id: organizationId },
        membership: { userId: salesPersonId, role: MembershipRole.SALES_PERSON },
      });

      const result1 = await submitProductRequest(previous, formData1);
      expect(result1.status).toBe("success");

      // Second submission with same SKU
      const formData2 = new FormData();
      formData2.set("productName", "Product Two");
      formData2.set("productSku", "DUP-SKU");
      formData2.set("baseUnitName", "Box");

      mocks.workspace.mockResolvedValueOnce({
        organization: { id: organizationId },
        membership: { userId: salesPersonId, role: MembershipRole.SALES_PERSON },
      });

      const result2 = await submitProductRequest(previous, formData2);

      expect(result2.status).toBe("error");
      expect(result2.message).toContain("SKU already exists");
    });

    it("should create audit log for product request", async () => {
      const formData = new FormData();
      formData.set("productName", "New Product");
      formData.set("productSku", "AUDIT-SKU");
      formData.set("baseUnitName", "Piece");

      mocks.workspace.mockResolvedValueOnce({
        organization: { id: organizationId },
        membership: { userId: salesPersonId, role: MembershipRole.SALES_PERSON, id: salesPersonMembershipId },
      });

      await submitProductRequest(previous, formData);

      const auditLogs = await prisma.auditLog.findMany({
        where: {
          organizationId,
          action: "product.request_submitted",
        },
      });

      expect(auditLogs.length).toBeGreaterThan(0);
      expect(auditLogs[0].actorId).toBe(salesPersonId);
    });

    it("should validate required fields", async () => {
      const formData = new FormData();
      formData.set("productName", "");
      formData.set("productSku", "VALID-SKU");
      formData.set("baseUnitName", "Piece");

      mocks.workspace.mockResolvedValueOnce({
        organization: { id: organizationId },
        membership: { userId: salesPersonId, role: MembershipRole.SALES_PERSON },
      });

      const result = await submitProductRequest(previous, formData);

      expect(result.status).toBe("error");
      expect(result.message).toContain("required");
    });
  });

  describe("submitStockRequest", () => {
    it("should allow SALES_PERSON to submit stock request", async () => {
      const formData = new FormData();
      formData.set("variantId", variantId);
      formData.set("quantity", "50");
      formData.set("reason", "Stock running low");

      mocks.workspace.mockResolvedValueOnce({
        organization: { id: organizationId },
        membership: { userId: salesPersonId, role: MembershipRole.SALES_PERSON },
        store: { id: storeId },
      });

      const result = await submitStockRequest(previous, formData);

      expect(result.status).toBe("success");
      expect(result.requestId).toBeDefined();

      const request = await prisma.productApprovalRequest.findUnique({
        where: { id: result.requestId! },
      });

      expect(request).toBeDefined();
      expect(request?.variantId).toBe(variantId);
      expect(request?.quantity?.toNumber()).toBe(50);
      expect(request?.status).toBe(ProductApprovalRequestStatus.PENDING);
      expect(request?.type).toBe(ProductApprovalRequestType.ADD_STOCK);
    });

    it("should reject stock request from non-SALES_PERSON", async () => {
      const formData = new FormData();
      formData.set("variantId", variantId);
      formData.set("quantity", "50");

      mocks.workspace.mockResolvedValueOnce({
        organization: { id: organizationId },
        membership: { userId: managerId, role: MembershipRole.MANAGER },
        store: { id: storeId },
      });

      const result = await submitStockRequest(previous, formData);

      expect(result.status).toBe("error");
      expect(result.message).toContain("do not have permission");
    });

    it("should reject stock request for non-existent variant", async () => {
      const formData = new FormData();
      formData.set("variantId", "non-existent-id");
      formData.set("quantity", "50");

      mocks.workspace.mockResolvedValueOnce({
        organization: { id: organizationId },
        membership: { userId: salesPersonId, role: MembershipRole.SALES_PERSON },
        store: { id: storeId },
      });

      const result = await submitStockRequest(previous, formData);

      expect(result.status).toBe("error");
      expect(result.message).toContain("not found");
    });

    it("should validate positive quantity", async () => {
      const formData = new FormData();
      formData.set("variantId", variantId);
      formData.set("quantity", "-50");

      mocks.workspace.mockResolvedValueOnce({
        organization: { id: organizationId },
        membership: { userId: salesPersonId, role: MembershipRole.SALES_PERSON },
        store: { id: storeId },
      });

      const result = await submitStockRequest(previous, formData);

      expect(result.status).toBe("error");
      expect(result.message).toContain("positive");
    });
  });

  describe("approveProductRequest", () => {
    it("should allow OWNER to approve product request", async () => {
      // Create a pending product request
      const request = await prisma.productApprovalRequest.create({
        data: {
          organizationId,
          requestedById: salesPersonId,
          type: ProductApprovalRequestType.ADD_PRODUCT,
          status: ProductApprovalRequestStatus.PENDING,
          productName: "Approve Test Product",
          productSku: "APPROVE-TEST",
          requestKey: `test-${randomUUID()}`,
          payload: { baseUnitName: "Piece" },
        },
      });

      const formData = new FormData();
      formData.set("requestId", request.id);

      mocks.workspace.mockResolvedValueOnce({
        organization: { id: organizationId },
        membership: { userId: ownerId, role: MembershipRole.OWNER },
        store: { id: storeId },
      });

      const result = await approveProductRequest(previous, formData);

      expect(result.status).toBe("success");
      expect(result.productId).toBeDefined();

      // Verify request status updated
      const updatedRequest = await prisma.productApprovalRequest.findUnique({
        where: { id: request.id },
      });

      expect(updatedRequest?.status).toBe(ProductApprovalRequestStatus.APPROVED);
      expect(updatedRequest?.decidedById).toBe(ownerId);
      expect(updatedRequest?.decidedAt).toBeDefined();

      // Verify product was created
      const product = await prisma.product.findUnique({
        where: { id: result.productId! },
      });

      expect(product).toBeDefined();
      expect(product?.name).toBe("Approve Test Product");
    });

    it("should allow MANAGER to approve product request", async () => {
      const request = await prisma.productApprovalRequest.create({
        data: {
          organizationId,
          requestedById: salesPersonId,
          type: ProductApprovalRequestType.ADD_PRODUCT,
          status: ProductApprovalRequestStatus.PENDING,
          productName: "Manager Approve Test",
          productSku: "MANAGER-APPROVE",
          requestKey: `test-${randomUUID()}`,
          payload: { baseUnitName: "Box" },
        },
      });

      const formData = new FormData();
      formData.set("requestId", request.id);

      mocks.workspace.mockResolvedValueOnce({
        organization: { id: organizationId },
        membership: { userId: managerId, role: MembershipRole.MANAGER },
        store: { id: storeId },
      });

      const result = await approveProductRequest(previous, formData);

      expect(result.status).toBe("success");

      const updatedRequest = await prisma.productApprovalRequest.findUnique({
        where: { id: request.id },
      });

      expect(updatedRequest?.status).toBe(ProductApprovalRequestStatus.APPROVED);
    });

    it("should reject approval from non-OWNER/MANAGER", async () => {
      const request = await prisma.productApprovalRequest.create({
        data: {
          organizationId,
          requestedById: salesPersonId,
          type: ProductApprovalRequestType.ADD_PRODUCT,
          status: ProductApprovalRequestStatus.PENDING,
          productName: "Test",
          productSku: "TEST-REJECT",
          requestKey: `test-${randomUUID()}`,
          payload: { baseUnitName: "Piece" },
        },
      });

      const formData = new FormData();
      formData.set("requestId", request.id);

      mocks.workspace.mockResolvedValueOnce({
        organization: { id: organizationId },
        membership: { userId: salesPersonId, role: MembershipRole.SALES_PERSON },
        store: { id: storeId },
      });

      const result = await approveProductRequest(previous, formData);

      expect(result.status).toBe("error");
      expect(result.message).toContain("do not have permission");
    });

    it("should create inventory level for approved product", async () => {
      const request = await prisma.productApprovalRequest.create({
        data: {
          organizationId,
          requestedById: salesPersonId,
          type: ProductApprovalRequestType.ADD_PRODUCT,
          status: ProductApprovalRequestStatus.PENDING,
          productName: "Inventory Test Product",
          productSku: "INV-TEST",
          requestKey: `test-${randomUUID()}`,
          payload: { baseUnitName: "Piece" },
        },
      });

      const formData = new FormData();
      formData.set("requestId", request.id);

      mocks.workspace.mockResolvedValueOnce({
        organization: { id: organizationId },
        membership: { userId: ownerId, role: MembershipRole.OWNER },
        store: { id: storeId },
      });

      const result = await approveProductRequest(previous, formData);

      // Get the created variant
      const product = await prisma.product.findUnique({
        where: { id: result.productId! },
        include: { variants: true },
      });

      const variant = product?.variants[0];
      expect(variant).toBeDefined();

      const inventoryLevel = await prisma.inventoryLevel.findFirst({
        where: {
          organizationId,
          storeId,
          variantId: variant?.id,
        },
      });

      expect(inventoryLevel).toBeDefined();
      expect(inventoryLevel?.quantity).toBe(0);
    });

    it("should handle stock increase approval", async () => {
      const request = await prisma.productApprovalRequest.create({
        data: {
          organizationId,
          storeId,
          requestedById: salesPersonId,
          type: ProductApprovalRequestType.ADD_STOCK,
          status: ProductApprovalRequestStatus.PENDING,
          variantId,
          quantity: new Prisma.Decimal(50),
          reason: "Stock increase",
          requestKey: `test-${randomUUID()}`,
          payload: {},
        },
      });

      const formData = new FormData();
      formData.set("requestId", request.id);

      mocks.workspace.mockResolvedValueOnce({
        organization: { id: organizationId },
        membership: { userId: ownerId, role: MembershipRole.OWNER },
        store: { id: storeId },
      });

      const result = await approveProductRequest(previous, formData);

      expect(result.status).toBe("success");

      const updatedRequest = await prisma.productApprovalRequest.findUnique({
        where: { id: request.id },
      });

      expect(updatedRequest?.status).toBe(ProductApprovalRequestStatus.APPROVED);

      // Verify inventory movement was created
      const movement = await prisma.inventoryMovement.findFirst({
        where: {
          organizationId,
          variantId,
        },
      });

      expect(movement).toBeDefined();
      expect(movement?.type).toBe("ADJUSTMENT");
    });
  });

  describe("rejectProductRequest", () => {
    it("should allow OWNER to reject request", async () => {
      const request = await prisma.productApprovalRequest.create({
        data: {
          organizationId,
          requestedById: salesPersonId,
          type: ProductApprovalRequestType.ADD_PRODUCT,
          status: ProductApprovalRequestStatus.PENDING,
          productName: "Reject Test",
          productSku: "REJECT-TEST",
          requestKey: `test-${randomUUID()}`,
          payload: { baseUnitName: "Piece" },
        },
      });

      const formData = new FormData();
      formData.set("requestId", request.id);
      formData.set("reason", "Product not in demand");

      mocks.workspace.mockResolvedValueOnce({
        organization: { id: organizationId },
        membership: { userId: ownerId, role: MembershipRole.OWNER },
      });

      const result = await rejectProductRequest(previous, formData);

      expect(result.status).toBe("success");

      const updatedRequest = await prisma.productApprovalRequest.findUnique({
        where: { id: request.id },
      });

      expect(updatedRequest?.status).toBe(ProductApprovalRequestStatus.REJECTED);
      expect(updatedRequest?.reason).toBe("Product not in demand");
      expect(updatedRequest?.decidedById).toBe(ownerId);
    });

    it("should create audit log for rejection", async () => {
      const request = await prisma.productApprovalRequest.create({
        data: {
          organizationId,
          requestedById: salesPersonId,
          type: ProductApprovalRequestType.ADD_PRODUCT,
          status: ProductApprovalRequestStatus.PENDING,
          productName: "Audit Reject Test",
          productSku: "AUDIT-REJECT",
          requestKey: `test-${randomUUID()}`,
          payload: { baseUnitName: "Piece" },
        },
      });

      const formData = new FormData();
      formData.set("requestId", request.id);
      formData.set("reason", "Insufficient market demand");

      mocks.workspace.mockResolvedValueOnce({
        organization: { id: organizationId },
        membership: { userId: ownerId, role: MembershipRole.OWNER, id: ownerMembershipId },
      });

      await rejectProductRequest(previous, formData);

      const auditLogs = await prisma.auditLog.findMany({
        where: {
          organizationId,
          action: "approval.rejected",
        },
      });

      expect(auditLogs.length).toBeGreaterThan(0);
      expect(auditLogs[0].actorId).toBe(ownerId);
    });

    it("should reject from non-OWNER/MANAGER", async () => {
      const request = await prisma.productApprovalRequest.create({
        data: {
          organizationId,
          requestedById: salesPersonId,
          type: ProductApprovalRequestType.ADD_PRODUCT,
          status: ProductApprovalRequestStatus.PENDING,
          productName: "Test",
          productSku: "PERM-REJECT",
          requestKey: `test-${randomUUID()}`,
          payload: { baseUnitName: "Piece" },
        },
      });

      const formData = new FormData();
      formData.set("requestId", request.id);
      formData.set("reason", "No reason");

      mocks.workspace.mockResolvedValueOnce({
        organization: { id: organizationId },
        membership: { userId: salesPersonId, role: MembershipRole.SALES_PERSON },
      });

      const result = await rejectProductRequest(previous, formData);

      expect(result.status).toBe("error");
      expect(result.message).toContain("do not have permission");
    });
  });
});
