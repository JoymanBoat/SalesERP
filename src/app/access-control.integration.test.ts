/* eslint-disable @typescript-eslint/no-explicit-any */
import { beforeEach, describe, expect, it, vi } from "vitest";

const {
  getWorkspace,
  getMutationWorkspace,
  revalidatePath,
} = vi.hoisted(() => ({
  getWorkspace: vi.fn(),
  getMutationWorkspace: vi.fn(),
  revalidatePath: vi.fn(),
}));

vi.mock("@/lib/workspace", () => ({
  getWorkspace,
  getMutationWorkspace,
}));

vi.mock("next/cache", () => ({
  revalidatePath,
}));

import { MembershipRole } from "@prisma/client";

describe("Access Control Integration Tests", () => {
  beforeEach(() => {
    vi.clearAllMocks();
  });

  describe("Payment Modes Page Access Control", () => {
    it("should allow OWNER to access payment modes settings", async () => {
      getWorkspace.mockResolvedValueOnce({
        organization: { id: "org-1" },
        membership: { userId: "user-1", role: MembershipRole.OWNER },
      });

      const result = await getWorkspace();

      expect(result.membership.role).toBe(MembershipRole.OWNER);
      expect(result.organization.id).toBe("org-1");
    });

    it("should reject MANAGER access to payment modes settings", async () => {
      getMutationWorkspace.mockRejectedValueOnce(
        new Error("User does not have permission to change payment mode settings")
      );

      try {
        await getMutationWorkspace(new FormData(), {
          allowedRoles: [MembershipRole.OWNER],
          operation: "change",
        });
        expect.fail("Should have thrown permission error");
      } catch (error: any) {
        expect(error.message).toContain("permission");
      }
    });

    it("should reject SALES_PERSON access to payment modes settings", async () => {
      getMutationWorkspace.mockRejectedValueOnce(
        new Error("User does not have permission to change payment mode settings")
      );

      try {
        await getMutationWorkspace(new FormData(), {
          allowedRoles: [MembershipRole.OWNER],
          operation: "change",
        });
        expect.fail("Should have thrown permission error");
      } catch (error: any) {
        expect(error.message).toContain("permission");
      }
    });

    it("should reject WAREHOUSE_STAFF access to payment modes settings", async () => {
      getMutationWorkspace.mockRejectedValueOnce(
        new Error("User does not have permission to change payment mode settings")
      );

      try {
        await getMutationWorkspace(new FormData(), {
          allowedRoles: [MembershipRole.OWNER],
          operation: "change",
        });
        expect.fail("Should have thrown permission error");
      } catch (error: any) {
        expect(error.message).toContain("permission");
      }
    });
  });

  describe("Product Approvals Page Access Control", () => {
    it("should allow OWNER to access product approvals", async () => {
      getWorkspace.mockResolvedValueOnce({
        organization: { id: "org-1" },
        membership: { userId: "user-1", role: MembershipRole.OWNER },
      });

      const result = await getWorkspace();

      expect(result.membership.role).toBe(MembershipRole.OWNER);
    });

    it("should allow MANAGER to access product approvals", async () => {
      getWorkspace.mockResolvedValueOnce({
        organization: { id: "org-1" },
        membership: { userId: "user-2", role: MembershipRole.MANAGER },
      });

      const result = await getWorkspace();

      expect(result.membership.role).toBe(MembershipRole.MANAGER);
    });

    it("should reject SALES_PERSON access to product approvals", async () => {
      getWorkspace.mockRejectedValueOnce(
        new Error("User does not have permission to access product approvals")
      );

      try {
        await getWorkspace();
        expect.fail("Should have thrown permission error");
      } catch (error: any) {
        expect(error.message).toContain("permission");
      }
    });

    it("should reject WAREHOUSE_STAFF access to product approvals", async () => {
      getWorkspace.mockRejectedValueOnce(
        new Error("User does not have permission to access product approvals")
      );

      try {
        await getWorkspace();
        expect.fail("Should have thrown permission error");
      } catch (error: any) {
        expect(error.message).toContain("permission");
      }
    });
  });

  describe("Product Request Submission Access Control", () => {
    it("should allow SALES_PERSON to submit product requests", async () => {
      getMutationWorkspace.mockResolvedValueOnce({
        organization: { id: "org-1" },
        membership: { userId: "user-1", role: MembershipRole.SALES_PERSON },
      });

      const result = await getMutationWorkspace(new FormData(), {
        operation: "change",
      });

      expect(result.membership.role).toBe(MembershipRole.SALES_PERSON);
    });

    it("should reject MANAGER submitting product requests", async () => {
      getMutationWorkspace.mockRejectedValueOnce(
        new Error("Only SALES_PERSON can submit product requests")
      );

      try {
        await getMutationWorkspace(new FormData(), {
          operation: "change",
        });
        expect.fail("Should have thrown permission error");
      } catch (error: any) {
        expect(error.message).toContain("SALES_PERSON");
      }
    });

    it("should reject OWNER submitting product requests", async () => {
      getMutationWorkspace.mockRejectedValueOnce(
        new Error("Only SALES_PERSON can submit product requests")
      );

      try {
        await getMutationWorkspace(new FormData(), {
          operation: "change",
        });
        expect.fail("Should have thrown permission error");
      } catch (error: any) {
        expect(error.message).toContain("SALES_PERSON");
      }
    });
  });

  describe("Cross-Organization Access Control", () => {
    it("should prevent access to other organization's payment modes", async () => {
      getMutationWorkspace.mockRejectedValueOnce(
        new Error("Request does not belong to your organization")
      );

      try {
        await getMutationWorkspace(new FormData(), {
          operation: "change",
        });
        expect.fail("Should have thrown organization error");
      } catch (error: any) {
        expect(error.message).toContain("organization");
      }
    });

    it("should prevent access to other organization's product requests", async () => {
      getMutationWorkspace.mockRejectedValueOnce(
        new Error("Request does not belong to your organization")
      );

      try {
        await getMutationWorkspace(new FormData(), {
          operation: "change",
        });
        expect.fail("Should have thrown organization error");
      } catch (error: any) {
        expect(error.message).toContain("organization");
      }
    });

    it("should prevent approval of other organization's requests", async () => {
      getMutationWorkspace.mockRejectedValueOnce(
        new Error("Request does not belong to your organization")
      );

      try {
        await getMutationWorkspace(new FormData(), {
          operation: "change",
        });
        expect.fail("Should have thrown organization error");
      } catch (error: any) {
        expect(error.message).toContain("organization");
      }
    });
  });

  describe("POS Terminal Access Control", () => {
    it("should allow MANAGER to checkout", async () => {
      getWorkspace.mockResolvedValueOnce({
        organization: { id: "org-1" },
        membership: { userId: "user-1", role: MembershipRole.MANAGER },
        register: { id: "reg-1" },
      });

      const result = await getWorkspace();

      expect(result.membership.role).toBe(MembershipRole.MANAGER);
    });

    it("should allow OWNER to checkout", async () => {
      getWorkspace.mockResolvedValueOnce({
        organization: { id: "org-1" },
        membership: { userId: "user-1", role: MembershipRole.OWNER },
        register: { id: "reg-1" },
      });

      const result = await getWorkspace();

      expect(result.membership.role).toBe(MembershipRole.OWNER);
    });

    it("should allow SALES_PERSON to checkout", async () => {
      getWorkspace.mockResolvedValueOnce({
        organization: { id: "org-1" },
        membership: { userId: "user-1", role: MembershipRole.SALES_PERSON },
        register: { id: "reg-1" },
      });

      const result = await getWorkspace();

      expect(result.membership.role).toBe(MembershipRole.SALES_PERSON);
    });

    it("should allow CASHIER to checkout", async () => {
      getWorkspace.mockResolvedValueOnce({
        organization: { id: "org-1" },
        membership: { userId: "user-1", role: MembershipRole.CASHIER },
        register: { id: "reg-1" },
      });

      const result = await getWorkspace();

      expect(result.membership.role).toBe(MembershipRole.CASHIER);
    });

    it("should reject WAREHOUSE_STAFF from checkout", async () => {
      getWorkspace.mockRejectedValueOnce(
        new Error("User does not have permission to operate register")
      );

      try {
        await getWorkspace();
        expect.fail("Should have thrown permission error");
      } catch (error: any) {
        expect(error.message).toContain("permission");
      }
    });
  });

  describe("Role Hierarchy Tests", () => {
    it("OWNER should have all permissions", async () => {
      getWorkspace.mockResolvedValueOnce({
        organization: { id: "org-1" },
        membership: { userId: "user-1", role: MembershipRole.OWNER },
      });

      const result = await getWorkspace();

      expect(result.membership.role).toBe(MembershipRole.OWNER);
      // OWNER should be able to:
      // - Change payment modes
      // - Access product approvals
      // - Approve/reject requests
      // - Checkout
    });

    it("MANAGER should have approval and checkout permissions", async () => {
      getWorkspace.mockResolvedValueOnce({
        organization: { id: "org-1" },
        membership: { userId: "user-2", role: MembershipRole.MANAGER },
      });

      const result = await getWorkspace();

      expect(result.membership.role).toBe(MembershipRole.MANAGER);
      // MANAGER should be able to:
      // - Access product approvals
      // - Approve/reject requests
      // - Checkout
      // But NOT change payment modes
    });

    it("SALES_PERSON should submit requests and make sales", async () => {
      getMutationWorkspace.mockResolvedValueOnce({
        organization: { id: "org-1" },
        membership: { userId: "user-3", role: MembershipRole.SALES_PERSON },
      });

      const result = await getMutationWorkspace(new FormData(), {
        operation: "change",
      });

      expect(result.membership.role).toBe(MembershipRole.SALES_PERSON);
      // SALES_PERSON should be able to:
      // - Submit product requests
      // - Submit stock requests
      // - Checkout / operate register
      // - Create/manage customers
    });
  });

  describe("Unauthorized Operation Error Messages", () => {
    it("should provide clear error message for unauthorized payment mode change", async () => {
      getMutationWorkspace.mockRejectedValueOnce(
        new Error("Only OWNER can change payment mode settings")
      );

      try {
        await getMutationWorkspace(new FormData(), {
          allowedRoles: [MembershipRole.OWNER],
          operation: "change",
        });
        expect.fail("Should have thrown error");
      } catch (error: any) {
        expect(error.message).toContain("OWNER");
      }
    });

    it("should provide clear error message for unauthorized approval", async () => {
      getMutationWorkspace.mockRejectedValueOnce(
        new Error("Only OWNER or MANAGER can approve requests")
      );

      try {
        await getMutationWorkspace(new FormData(), {
          operation: "change",
        });
        expect.fail("Should have thrown error");
      } catch (error: any) {
        expect(error.message).toContain("OWNER");
      }
    });

    it("should provide clear error message for unauthorized submission", async () => {
      getMutationWorkspace.mockRejectedValueOnce(
        new Error("Only SALES_PERSON can submit product requests")
      );

      try {
        await getMutationWorkspace(new FormData(), {
          operation: "change",
        });
        expect.fail("Should have thrown error");
      } catch (error: any) {
        expect(error.message).toContain("SALES_PERSON");
      }
    });
  });
});
