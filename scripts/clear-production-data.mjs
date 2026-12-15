#!/usr/bin/env node
/**
 * Clear test business data from production database
 * Keeps superuser account(s) and removes all business data
 * Usage: node scripts/clear-production-data.mjs
 */

import { PrismaClient } from '@prisma/client';
import readline from 'readline';

const prisma = new PrismaClient();

const rl = readline.createInterface({
  input: process.stdin,
  output: process.stdout,
});

function askQuestion(query) {
  return new Promise((resolve) => rl.question(query, resolve));
}

async function getSuperuserCount() {
  const superusers = await prisma.user.findMany({
    where: {
      platformAdmin: {
        isNot: null,
      },
    },
    select: {
      id: true,
      email: true,
      name: true,
    },
  });

  return superusers;
}

async function getDataStats() {
  const stats = await Promise.all([
    prisma.organization.count(),
    prisma.store.count(),
    prisma.product.count(),
    prisma.customer.count(),
    prisma.order.count(),
    prisma.purchaseOrder.count(),
    prisma.user.count(),
  ]);

  return {
    organizations: stats[0],
    stores: stats[1],
    products: stats[2],
    customers: stats[3],
    orders: stats[4],
    purchaseOrders: stats[5],
    users: stats[6],
  };
}

async function clearTestData() {
  try {
    console.log('\n╔════════════════════════════════════════════════════════╗');
    console.log('║      PRODUCTION DATA CLEANUP - CONFIRM ACTION           ║');
    console.log('╚════════════════════════════════════════════════════════╝\n');

    // Check superusers
    console.log('🔍 Checking superuser account(s)...');
    const superusers = await getSuperuserCount();
    
    if (superusers.length === 0) {
      console.log('❌ ERROR: No superuser account found!');
      console.log('   Please create a platform admin account first.');
      process.exit(1);
    }

    console.log(`✅ Found ${superusers.length} superuser account(s):\n`);
    superusers.forEach((user, i) => {
      console.log(`   ${i + 1}. ${user.email} (${user.name || 'No name'})`);
    });

    // Show current data
    console.log('\n📊 Current database statistics:\n');
    const beforeStats = await getDataStats();
    console.log(`   Organizations: ${beforeStats.organizations}`);
    console.log(`   Stores:        ${beforeStats.stores}`);
    console.log(`   Products:      ${beforeStats.products}`);
    console.log(`   Customers:     ${beforeStats.customers}`);
    console.log(`   Orders:        ${beforeStats.orders}`);
    console.log(`   Purchase Orders: ${beforeStats.purchaseOrders}`);
    console.log(`   Users:         ${beforeStats.users}`);

    console.log('\n⚠️  ACTION: This will DELETE all organizations and business data.');
    console.log('   Superuser account(s) will be preserved.');
    console.log('   This CANNOT be undone!\n');

    const confirm = await askQuestion('Type "YES I UNDERSTAND" to proceed: ');

    if (confirm !== 'YES I UNDERSTAND') {
      console.log('\n❌ Cleanup cancelled.');
      process.exit(0);
    }

    console.log('\n🗑️  Clearing test data...\n');

    // Get all organizations to delete
    const orgsToDelete = await prisma.organization.findMany({
      select: { id: true, name: true },
    });

    console.log(`   Deleting ${orgsToDelete.length} organization(s)...`);
    
    // Delete each organization (cascade will handle related data)
    for (const org of orgsToDelete) {
      await prisma.organization.delete({
        where: { id: org.id },
      });
      console.log(`   ✓ Deleted: ${org.name}`);
    }

    // Clean up orphaned data
    console.log('\n   Cleaning up orphaned records...');
    
    const authTokensDeleted = await prisma.authToken.deleteMany({
      where: {
        userId: {
          notIn: (await prisma.user.findMany({
            select: { id: true },
          })).map(u => u.id),
        },
      },
    });
    console.log(`   ✓ Removed ${authTokensDeleted.count} orphaned auth tokens`);

    const sessionsCleaned = await prisma.session.deleteMany({
      where: {
        expiresAt: {
          lt: new Date(),
        },
      },
    });
    console.log(`   ✓ Removed ${sessionsCleaned.count} expired sessions`);

    // Show final stats
    console.log('\n📊 Final database statistics:\n');
    const afterStats = await getDataStats();
    console.log(`   Organizations: ${afterStats.organizations}`);
    console.log(`   Stores:        ${afterStats.stores}`);
    console.log(`   Products:      ${afterStats.products}`);
    console.log(`   Customers:     ${afterStats.customers}`);
    console.log(`   Orders:        ${afterStats.orders}`);
    console.log(`   Purchase Orders: ${afterStats.purchaseOrders}`);
    console.log(`   Users:         ${afterStats.users} (unchanged, superuser preserved)`);

    console.log('\n✅ Cleanup complete!\n');
    console.log('Database is now ready for production with clean business data.');
    console.log('Superuser account(s) remain intact.\n');

  } catch (error) {
    console.error('❌ Error during cleanup:', error.message);
    process.exit(1);
  } finally {
    rl.close();
    await prisma.$disconnect();
  }
}

// Run the cleanup
clearTestData();
