'use server';

import { ProductApprovalRequestType, ProductApprovalRequestStatus, Prisma } from '@prisma/client';
import { z } from 'zod';

import { getMutationWorkspace } from '@/lib/workspace';
import { prisma } from '@/lib/prisma';

// Validation schemas
const submitProductRequestSchema = z.object({
  productName: z.string().min(1, 'Product name is required').max(255),
  productSku: z.string().min(1, 'SKU is required').max(100),
  baseUnitName: z.string().min(1, 'Base unit name is required').max(50),
  categoryId: z.string().optional(),
  reason: z.string().max(1000).optional(),
});

const submitStockRequestSchema = z.object({
  variantId: z.string(),
  quantity: z.coerce.number().positive('Quantity must be positive'),
  storeId: z.string().optional(),
  reason: z.string().max(1000).optional(),
});

const approveRequestSchema = z.object({
  requestId: z.string(),
});

const rejectRequestSchema = z.object({
  requestId: z.string(),
  reason: z.string().max(1000),
});

export type ApprovalActionResult = {
  status: 'error' | 'success' | 'idle';
  message?: string;
  requestId?: string;
  productId?: string;
};

export async function submitProductRequest(
  _previousState: ApprovalActionResult,
  formData: FormData
): Promise<ApprovalActionResult> {
  try {
    // Parse and validate input
    const productName = formData.get('productName');
    const productSku = formData.get('productSku');
    const baseUnitName = formData.get('baseUnitName');
    const categoryId = formData.get('categoryId');
    const reason = formData.get('reason');

    const validated = submitProductRequestSchema.parse({
      productName,
      productSku,
      baseUnitName,
      categoryId: categoryId || undefined,
      reason: reason || undefined,
    });

    // Get workspace (validates auth and permissions)
    const { membership, organization } = await getMutationWorkspace(formData, {
      operation: 'change',
    });

    // Verify user is SALES_PERSON in this organization
    if (membership.role !== 'SALES_PERSON') {
      return { status: 'error', message: 'You do not have permission to submit product requests' };
    }

    // Check if product with same SKU already exists
    const existingVariant = await prisma.productVariant.findFirst({
      where: {
        organizationId: organization.id,
        sku: validated.productSku,
      },
    });

    if (existingVariant) {
      return { status: 'error', message: 'A product variant with this SKU already exists' };
    }

    // Create the approval request
    const requestKey = `product-${organization.id}-${validated.productSku}-${Date.now()}`;

    const request = await prisma.productApprovalRequest.create({
      data: {
        organizationId: organization.id,
        requestedById: membership.userId,
        type: ProductApprovalRequestType.ADD_PRODUCT,
        status: ProductApprovalRequestStatus.PENDING,
        productName: validated.productName,
        productSku: validated.productSku,
        reason: validated.reason,
        requestKey,
        payload: {
          baseUnitName: validated.baseUnitName,
          categoryId: validated.categoryId,
          // eslint-disable-next-line @typescript-eslint/no-explicit-any
        } as Record<string, any>,
      },
    });

    // Audit log
    await prisma.auditLog.create({
      data: {
        organizationId: organization.id,
        actorId: membership.userId,
        action: 'product.request_submitted',
        entityType: 'ProductApprovalRequest',
        entityId: request.id,
      },
    });

    return { status: 'success', message: 'Product request submitted for approval', requestId: request.id };
  } catch (error) {
    if (error instanceof z.ZodError) {
      return { status: 'error', message: error.issues[0]?.message || 'Validation failed' };
    }
    console.error('Submit product request error:', error);
    return { status: 'error', message: 'Failed to submit product request' };
  }
}

export async function submitStockRequest(
  _previousState: ApprovalActionResult,
  formData: FormData
): Promise<ApprovalActionResult> {
  try {
    // Parse and validate input
    const quantity = formData.get('quantity');
    const variantId = formData.get('variantId');
    const storeId = formData.get('storeId');
    const reason = formData.get('reason');

    const validated = submitStockRequestSchema.parse({
      variantId,
      quantity,
      storeId: storeId || undefined,
      reason: reason || undefined,
    });

    // Get workspace (validates auth and permissions)
    const { membership, organization, store } = await getMutationWorkspace(formData, {
      operation: 'change',
    });

    // Verify user is SALES_PERSON in this organization
    if (membership.role !== 'SALES_PERSON') {
      return { status: 'error', message: 'You do not have permission to submit stock requests' };
    }

    // Verify variant exists
    const variant = await prisma.productVariant.findUnique({
      where: { id: validated.variantId },
    });

    if (!variant) {
      return { status: 'error', message: 'Product variant not found' };
    }

    // Create the approval request
    const requestKey = `stock-${organization.id}-${validated.variantId}-${Date.now()}`;

    const request = await prisma.productApprovalRequest.create({
      data: {
        organizationId: organization.id,
        storeId: store.id,
        requestedById: membership.userId,
        type: ProductApprovalRequestType.ADD_STOCK,
        status: ProductApprovalRequestStatus.PENDING,
        variantId: validated.variantId,
        quantity: new Prisma.Decimal(validated.quantity),
        reason: validated.reason,
        requestKey,
        // eslint-disable-next-line @typescript-eslint/no-explicit-any
        payload: {} as Record<string, any>,
      },
    });

    // Audit log
    await prisma.auditLog.create({
      data: {
        organizationId: organization.id,
        actorId: membership.userId,
        action: 'stock.request_submitted',
        entityType: 'ProductApprovalRequest',
        entityId: request.id,
      },
    });

    return { status: 'success', message: 'Stock request submitted for approval', requestId: request.id };
  } catch (error) {
    if (error instanceof z.ZodError) {
      return { status: 'error', message: error.issues[0]?.message || 'Validation failed' };
    }
    console.error('Submit stock request error:', error);
    return { status: 'error', message: 'Failed to submit stock request' };
  }
}

export async function approveProductRequest(
  _previousState: ApprovalActionResult,
  formData: FormData
): Promise<ApprovalActionResult> {
  try {
    // Parse and validate input
    const requestId = formData.get('requestId');

    const validated = approveRequestSchema.parse({
      requestId,
    });

    // Get workspace (validates auth and permissions)
    const { membership, organization, store } = await getMutationWorkspace(formData, {
      operation: 'change',
    });

    // Verify user is OWNER or MANAGER in this organization
    if (!['OWNER', 'MANAGER'].includes(membership.role)) {
      return { status: 'error', message: 'You do not have permission to approve requests' };
    }

    // Find the approval request
    const request = await prisma.productApprovalRequest.findUnique({
      where: { id: validated.requestId },
    });

    if (!request) {
      return { status: 'error', message: 'Request not found' };
    }

    if (request.organizationId !== organization.id) {
      return { status: 'error', message: 'Request does not belong to your organization' };
    }

    if (request.status !== ProductApprovalRequestStatus.PENDING) {
      return { status: 'error', message: 'Request has already been decided' };
    }

    // Update request status
    // eslint-disable-next-line @typescript-eslint/no-unused-vars
    const _updatedRequest = await prisma.productApprovalRequest.update({
      where: { id: validated.requestId },
      data: {
        status: ProductApprovalRequestStatus.APPROVED,
        decidedById: membership.userId,
        decidedAt: new Date(),
      },
    });

    // If this is an ADD_PRODUCT request, create the product and variant
    if (request.type === ProductApprovalRequestType.ADD_PRODUCT) {
      // eslint-disable-next-line @typescript-eslint/no-explicit-any
      const payload = request.payload as Record<string, any>;
      const categoryId = payload.categoryId as string | undefined;
      const baseUnitName = payload.baseUnitName as string;

      const product = await prisma.product.create({
        data: {
          organizationId: organization.id,
          categoryId: categoryId || undefined,
          name: request.productName || 'Product',
          taxTreatment: 'STANDARD',
        },
      });

      // Create the variant
      const variant = await prisma.productVariant.create({
        data: {
          organizationId: organization.id,
          productId: product.id,
          sku: request.productSku || '',
          name: 'Default',
          unitPrice: new Prisma.Decimal(0),
          singleUnitPrice: new Prisma.Decimal(0),
          baseUnitName,
          trackInventory: true,
        },
      });

      // Create initial inventory level for the new variant
      await prisma.inventoryLevel.create({
        data: {
          organizationId: organization.id,
          storeId: store.id,
          variantId: variant.id,
          quantity: 0,
          reserved: 0,
          reorderPoint: 0,
        },
      });

      // Audit log for product approval
      await prisma.auditLog.create({
        data: {
          organizationId: organization.id,
          actorId: membership.userId,
          action: 'product.approval_approved',
          entityType: 'Product',
          entityId: product.id,
        },
      });

      return { status: 'success', message: 'Product request approved and product created', productId: product.id };
    }

    // If this is an ADD_STOCK request, create an inventory movement
    if (request.type === ProductApprovalRequestType.ADD_STOCK) {
      await prisma.inventoryMovement.create({
        data: {
          organizationId: organization.id,
          storeId: store.id,
          variantId: request.variantId || '',
          createdById: membership.userId,
          type: 'ADJUSTMENT',
          quantityDelta: parseInt(request.quantity?.toString() || '0'),
          reason: request.reason || 'Stock addition approved',
        },
      });

      // Audit log for stock approval
      await prisma.auditLog.create({
        data: {
          organizationId: organization.id,
          actorId: membership.userId,
          action: 'stock.approval_approved',
          entityType: 'ProductApprovalRequest',
          entityId: request.id,
        },
      });

      return { status: 'success', message: 'Stock request approved and inventory adjusted' };
    }

    return { status: 'success', message: 'Request approved', requestId: request.id };
  } catch (error) {
    if (error instanceof z.ZodError) {
      return { status: 'error', message: error.issues[0]?.message || 'Validation failed' };
    }
    console.error('Approve request error:', error);
    return { status: 'error', message: 'Failed to approve request' };
  }
}

export async function rejectProductRequest(
  _previousState: ApprovalActionResult,
  formData: FormData
): Promise<ApprovalActionResult> {
  try {
    // Parse and validate input
    const requestId = formData.get('requestId');
    const reason = formData.get('reason');

    const validated = rejectRequestSchema.parse({
      requestId,
      reason,
    });

    // Get workspace (validates auth and permissions)
    const { membership, organization } = await getMutationWorkspace(formData, {
      operation: 'change',
    });

    // Verify user is OWNER or MANAGER in this organization
    if (!['OWNER', 'MANAGER'].includes(membership.role)) {
      return { status: 'error', message: 'You do not have permission to reject requests' };
    }

    // Find the approval request
    const request = await prisma.productApprovalRequest.findUnique({
      where: { id: validated.requestId },
    });

    if (!request) {
      return { status: 'error', message: 'Request not found' };
    }

    if (request.organizationId !== organization.id) {
      return { status: 'error', message: 'Request does not belong to your organization' };
    }

    if (request.status !== ProductApprovalRequestStatus.PENDING) {
      return { status: 'error', message: 'Request has already been decided' };
    }

    // Update request status
    // eslint-disable-next-line @typescript-eslint/no-unused-vars
    const _updatedRequest = await prisma.productApprovalRequest.update({
      where: { id: validated.requestId },
      data: {
        status: ProductApprovalRequestStatus.REJECTED,
        decidedById: membership.userId,
        decidedAt: new Date(),
        reason: validated.reason,
      },
    });

    // Audit log
    await prisma.auditLog.create({
      data: {
        organizationId: organization.id,
        actorId: membership.userId,
        action: 'approval.rejected',
        entityType: 'ProductApprovalRequest',
        entityId: request.id,
      },
    });

    return { status: 'success', message: 'Request rejected', requestId: request.id };
  } catch (error) {
    if (error instanceof z.ZodError) {
      return { status: 'error', message: error.issues[0]?.message || 'Validation failed' };
    }
    console.error('Reject request error:', error);
    return { status: 'error', message: 'Failed to reject request' };
  }
}
