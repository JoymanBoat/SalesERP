docker : pg_dump: last built-in OID is 16383
At line:2 char:1
+ docker compose exec -T db pg_dump -U saleserp_app -d saleserp --verbo ...
+ ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : NotSpecified: (pg_dump: last built-in OID is 16383:String) [], RemoteException
    + FullyQualifiedErrorId : NativeCommandError
 
pg_dump: reading extensions
pg_dump: identifying extension members
pg_dump: reading schemas
pg_dump: reading user-defined tables
pg_dump: reading user-defined functions
pg_dump: reading user-defined types
pg_dump: reading procedural languages
pg_dump: reading user-defined aggregate functions
pg_dump: reading user-defined operators
pg_dump: reading user-defined access methods
pg_dump: reading user-defined operator classes
pg_dump: reading user-defined operator families
pg_dump: reading user-defined text search parsers
pg_dump: reading user-defined text search templates
pg_dump: reading user-defined text search dictionaries
pg_dump: reading user-defined text search configurations
pg_dump: reading user-defined foreign-data wrappers
pg_dump: reading user-defined foreign servers
pg_dump: reading default privileges
pg_dump: reading user-defined collations
pg_dump: reading user-defined conversions
pg_dump: reading type casts
pg_dump: reading transforms
pg_dump: reading table inheritance information
pg_dump: reading event triggers
pg_dump: finding extension tables
pg_dump: finding inheritance relationships
pg_dump: reading column info for interesting tables
pg_dump: finding table default expressions
pg_dump: finding table check constraints
pg_dump: flagging inherited columns in subtables
pg_dump: reading partitioning data
pg_dump: reading indexes
pg_dump: flagging indexes in partitioned tables
pg_dump: reading extended statistics
pg_dump: reading constraints
pg_dump: reading triggers
pg_dump: reading rewrite rules
pg_dump: reading policies
pg_dump: reading row-level security policies
pg_dump: reading publications
pg_dump: reading publication membership of tables
pg_dump: reading publication membership of schemas
pg_dump: reading subscriptions
pg_dump: reading subscription membership of tables
pg_dump: reading large objects
pg_dump: reading dependency data
pg_dump: saving encoding = UTF8
pg_dump: saving "standard_conforming_strings = on"
pg_dump: saving "search_path = "
pg_dump: creating EXTENSION "pg_trgm"
pg_dump: creating COMMENT "EXTENSION pg_trgm"
pg_dump: creating TYPE "public.AuthTokenType"
pg_dump: creating TYPE "public.GiftCardTransactionType"
pg_dump: creating TYPE "public.InventoryMovementType"
pg_dump: creating TYPE "public.LoyaltyTransactionType"
pg_dump: creating TYPE "public.MembershipRole"
pg_dump: creating TYPE "public.NotificationType"
pg_dump: creating TYPE "public.OrderStatus"
pg_dump: creating TYPE "public.OrganizationSubscriptionKind"
pg_dump: creating TYPE "public.PaymentMethod"
pg_dump: creating TYPE "public.PaymentStatus"
pg_dump: creating TYPE "public.PromotionType"
pg_dump: creating TYPE "public.PurchaseOrderStatus"
pg_dump: creating TYPE "public.SubscriptionBillingPeriod"
pg_dump: creating TYPE "public.SupplierContactMethod"
pg_dump: creating TYPE "public.TaxComponent"
pg_dump: creating TYPE "public.TaxTreatment"
pg_dump: creating TABLE "public.Account"
pg_dump: creating TABLE "public.AuditLog"
pg_dump: creating TABLE "public.AuthToken"
pg_dump: creating TABLE "public.Category"
pg_dump: creating TABLE "public.Customer"
pg_dump: creating TABLE "public.CustomerLoyaltyTransaction"
pg_dump: creating TABLE "public.EmployeeInvitation"
pg_dump: creating TABLE "public.GiftCard"
pg_dump: creating TABLE "public.GiftCardTransaction"
pg_dump: creating TABLE "public.InAppNotification"
pg_dump: creating TABLE "public.InventoryLevel"
pg_dump: creating TABLE "public.InventoryMovement"
pg_dump: creating TABLE "public.InventoryReservation"
pg_dump: creating TABLE "public.Order"
pg_dump: creating TABLE "public.OrderItem"
pg_dump: creating TABLE "public.Organization"
pg_dump: creating TABLE "public.OrganizationMembership"
pg_dump: creating TABLE "public.OrganizationStoreAssignment"
pg_dump: creating TABLE "public.OrganizationSubscription"
pg_dump: creating TABLE "public.Payment"
pg_dump: creating TABLE "public.PlatformAdmin"
pg_dump: creating TABLE "public.PlatformAuditEvent"
pg_dump: creating TABLE "public.PosRegister"
pg_dump: creating TABLE "public.PosRegisterAssignment"
pg_dump: creating TABLE "public.Product"
pg_dump: creating TABLE "public.ProductOption"
pg_dump: creating TABLE "public.ProductVariant"
pg_dump: creating TABLE "public.ProductVariantOption"
--
-- PostgreSQL database dump
--

\restrict xfazQRuhAyYwsJSX3knpz7IwqXMvV88js3ETBEMenbR2hQ1ysd12eUBbPUt4AJJ

-- Dumped from database version 17.11 (Debian 17.11-1.pgdg13+2)
-- Dumped by pg_dump version 17.11 (Debian 17.11-1.pgdg13+2)

-- Started on 2026-12-19 14:44:45 UTC

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- TOC entry 2 (class 3079 OID 25977)
-- Name: pg_trgm; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pg_trgm WITH SCHEMA public;


--
-- TOC entry 4285 (class 0 OID 0)
-- Dependencies: 2
-- Name: EXTENSION pg_trgm; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION pg_trgm IS 'text similarity measurement and index searching based on trigrams';


--
-- TOC entry 1088 (class 1247 OID 25743)
-- Name: AuthTokenType; Type: TYPE; Schema: public; Owner: saleserp_app
--

CREATE TYPE public."AuthTokenType" AS ENUM (
    'PASSWORD_RESET',
    'EMAIL_VERIFICATION'
);


ALTER TYPE public."AuthTokenType" OWNER TO saleserp_app;

--
-- TOC entry 1070 (class 1247 OID 25609)
-- Name: GiftCardTransactionType; Type: TYPE; Schema: public; Owner: saleserp_app
--

CREATE TYPE public."GiftCardTransactionType" AS ENUM (
    'ISSUE',
    'REDEEM',
    'REFUND'
);


ALTER TYPE public."GiftCardTransactionType" OWNER TO saleserp_app;

--
-- TOC entry 935 (class 1247 OID 24600)
-- Name: InventoryMovementType; Type: TYPE; Schema: public; Owner: saleserp_app
--

CREATE TYPE public."InventoryMovementType" AS ENUM (
    'RECEIPT',
    'SALE',
    'RETURN',
    'ADJUSTMENT',
    'TRANSFER_IN',
    'TRANSFER_OUT',
    'DAMAGE',
    'SUPPLIER_RETURN'
);


ALTER TYPE public."InventoryMovementType" OWNER TO saleserp_app;

--
-- TOC entry 1064 (class 1247 OID 25563)
-- Name: LoyaltyTransactionType; Type: TYPE; Schema: public; Owner: saleserp_app
--

CREATE TYPE public."LoyaltyTransactionType" AS ENUM (
    'EARN',
    'REDEEM',
    'EARN_REVERSAL',
    'REDEEM_REVERSAL'
);


ALTER TYPE public."LoyaltyTransactionType" OWNER TO saleserp_app;

--
-- TOC entry 932 (class 1247 OID 24587)
-- Name: MembershipRole; Type: TYPE; Schema: public; Owner: saleserp_app
--

CREATE TYPE public."MembershipRole" AS ENUM (
    'OWNER',
    'MANAGER',
    'CASHIER',
    'INVENTORY_MANAGER',
    'ACCOUNTANT',
    'CUSTOMER_SUPPORT'
);


ALTER TYPE public."MembershipRole" OWNER TO saleserp_app;

--
-- TOC entry 1094 (class 1247 OID 25763)
-- Name: NotificationType; Type: TYPE; Schema: public; Owner: saleserp_app
--

CREATE TYPE public."NotificationType" AS ENUM (
    'LOW_STOCK',
    'SUPPLIER_FOLLOW_UP',
    'SUPPLIER_INVOICE_OVERDUE',
    'SUPPLIER_INVOICE_DUE_SOON',
    'DAILY_SALES_SUMMARY'
);


ALTER TYPE public."NotificationType" OWNER TO saleserp_app;

--
-- TOC entry 938 (class 1247 OID 24616)
-- Name: OrderStatus; Type: TYPE; Schema: public; Owner: saleserp_app
--

CREATE TYPE public."OrderStatus" AS ENUM (
    'DRAFT',
    'PENDING',
    'PARTIALLY_PAID',
    'PAID',
    'PARTIALLY_REFUNDED',
    'REFUNDED',
    'CANCELLED'
);


ALTER TYPE public."OrderStatus" OWNER TO saleserp_app;

--
-- TOC entry 1127 (class 1247 OID 25945)
-- Name: OrganizationSubscriptionKind; Type: TYPE; Schema: public; Owner: saleserp_app
--

CREATE TYPE public."OrganizationSubscriptionKind" AS ENUM (
    'TRIAL',
    'PAID'
);


ALTER TYPE public."OrganizationSubscriptionKind" OWNER TO saleserp_app;

--
-- TOC entry 941 (class 1247 OID 24632)
-- Name: PaymentMethod; Type: TYPE; Schema: public; Owner: saleserp_app
--

CREATE TYPE public."PaymentMethod" AS ENUM (
    'CASH',
    'CARD',
    'BANK_TRANSFER',
    'MOBILE_MONEY',
    'GIFT_CARD',
    'STORE_CREDIT',
    'OTHER'
);


ALTER TYPE public."PaymentMethod" OWNER TO saleserp_app;

--
-- TOC entry 944 (class 1247 OID 24648)
-- Name: PaymentStatus; Type: TYPE; Schema: public; Owner: saleserp_app
--

CREATE TYPE public."PaymentStatus" AS ENUM (
    'PENDING',
    'AUTHORIZED',
    'SUCCEEDED',
    'FAILED',
    'REFUNDED',
    'PARTIALLY_REFUNDED'
);


ALTER TYPE public."PaymentStatus" OWNER TO saleserp_app;

--
-- TOC entry 1058 (class 1247 OID 25533)
-- Name: PromotionType; Type: TYPE; Schema: public; Owner: saleserp_app
--

CREATE TYPE public."PromotionType" AS ENUM (
    'PERCENTAGE',
    'FIXED'
);


ALTER TYPE public."PromotionType" OWNER TO saleserp_app;

--
-- TOC entry 1001 (class 1247 OID 24998)
-- Name: PurchaseOrderStatus; Type: TYPE; Schema: public; Owner: saleserp_app
--

CREATE TYPE public."PurchaseOrderStatus" AS ENUM (
    'ORDERED',
    'PARTIALLY_RECEIVED',
    'RECEIVED',
    'CANCELLED'
);


ALTER TYPE public."PurchaseOrderStatus" OWNER TO saleserp_app;

--
-- TOC entry 1121 (class 1247 OID 25907)
-- Name: SubscriptionBillingPeriod; Type: TYPE; Schema: public; Owner: saleserp_app
--

CREATE TYPE public."SubscriptionBillingPeriod" AS ENUM (
    'MONTHLY',
    'ANNUAL'
);


ALTER TYPE public."SubscriptionBillingPeriod" OWNER TO saleserp_app;

--
-- TOC entry 1082 (class 1247 OID 25700)
-- Name: SupplierContactMethod; Type: TYPE; Schema: public; Owner: saleserp_app
--

CREATE TYPE public."SupplierContactMethod" AS ENUM (
    'PHONE',
    'EMAIL',
    'IN_PERSON',
    'OTHER'
);


ALTER TYPE public."SupplierContactMethod" OWNER TO saleserp_app;

--
-- TOC entry 1103 (class 1247 OID 25810)
-- Name: TaxComponent; Type: TYPE; Schema: public; Owner: saleserp_app
--

CREATE TYPE public."TaxComponent" AS ENUM (
    'VAT',
    'NHIL',
    'GETFUND'
);


ALTER TYPE public."TaxComponent" OWNER TO saleserp_app;

--
-- TOC entry 1100 (class 1247 OID 25800)
-- Name: TaxTreatment; Type: TYPE; Schema: public; Owner: saleserp_app
--

CREATE TYPE public."TaxTreatment" AS ENUM (
    'STANDARD',
    'ZERO_RATED',
    'EXEMPT',
    'RELIEVED'
);


ALTER TYPE public."TaxTreatment" OWNER TO saleserp_app;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 233 (class 1259 OID 24787)
-- Name: Account; Type: TABLE; Schema: public; Owner: saleserp_app
--

CREATE TABLE public."Account" (
    "userId" text NOT NULL,
    type text NOT NULL,
    provider text NOT NULL,
    "providerAccountId" text NOT NULL,
    refresh_token text,
    access_token text,
    expires_at integer,
    token_type text,
    scope text,
    id_token text,
    session_state text
);


ALTER TABLE public."Account" OWNER TO saleserp_app;

--
-- TOC entry 232 (class 1259 OID 24779)
-- Name: AuditLog; Type: TABLE; Schema: public; Owner: saleserp_app
--

CREATE TABLE public."AuditLog" (
    id text NOT NULL,
    "organizationId" text NOT NULL,
    "actorId" text,
    action text NOT NULL,
    "entityType" text NOT NULL,
    "entityId" text,
    details jsonb,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public."AuditLog" OWNER TO saleserp_app;

--
-- TOC entry 261 (class 1259 OID 25746)
-- Name: AuthToken; Type: TABLE; Schema: public; Owner: saleserp_app
--

CREATE TABLE public."AuthToken" (
    id text NOT NULL,
    "userId" text NOT NULL,
    "tokenHash" text NOT NULL,
    type public."AuthTokenType" NOT NULL,
    "expiresAt" timestamp(3) without time zone NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public."AuthToken" OWNER TO saleserp_app;

--
-- TOC entry 223 (class 1259 OID 24699)
-- Name: Category; Type: TABLE; Schema: public; Owner: saleserp_app
--

CREATE TABLE public."Category" (
    id text NOT NULL,
    "organizationId" text NOT NULL,
    name text NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


ALTER TABLE public."Category" OWNER TO saleserp_app;

--
-- TOC entry 228 (class 1259 OID 24743)
-- Name: Customer; Type: TABLE; Schema: public; Owner: saleserp_app
--

CREATE TABLE public."Customer" (
    id text NOT NULL,
    "organizationId" text NOT NULL,
    "firstName" text NOT NULL,
    "lastName" text,
    email text,
    phone text,
    notes text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL,
    "archivedAt" timestamp(3) without time zone,
    "loyaltyPoints" bigint DEFAULT 0 NOT NULL
);


ALTER TABLE public."Customer" OWNER TO saleserp_app;

--
-- TOC entry 256 (class 1259 OID 25577)
-- Name: CustomerLoyaltyTransaction; Type: TABLE; Schema: public; Owner: saleserp_app
--

CREATE TABLE public."CustomerLoyaltyTransaction" (
    id text NOT NULL,
    "organizationId" text NOT NULL,
    "customerId" text NOT NULL,
    "orderId" text,
    "refundId" text,
    type public."LoyaltyTransactionType" NOT NULL,
    "pointsDelta" bigint NOT NULL,
    reason text NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public."CustomerLoyaltyTransaction" OWNER TO saleserp_app;

--
-- TOC entry 264 (class 1259 OID 25845)
-- Name: EmployeeInvitation; Type: TABLE; Schema: public; Owner: saleserp_app
--

CREATE TABLE public."EmployeeInvitation" (
    id text NOT NULL,
    "organizationId" text NOT NULL,
    "invitedById" text NOT NULL,
    email text NOT NULL,
    role public."MembershipRole" NOT NULL,
    "storeIds" text[] NOT NULL,
    "registerIds" text[] NOT NULL,
    "tokenHash" text NOT NULL,
    "expiresAt" timestamp(3) without time zone NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public."EmployeeInvitation" OWNER TO saleserp_app;

--
-- TOC entry 257 (class 1259 OID 25617)
-- Name: GiftCard; Type: TABLE; Schema: public; Owner: saleserp_app
--

CREATE TABLE public."GiftCard" (
    id text NOT NULL,
    "organizationId" text NOT NULL,
    "codeHash" text NOT NULL,
    "codeLastFour" text NOT NULL,
    "initialBalance" numeric(12,2) NOT NULL,
    balance numeric(12,2) NOT NULL,
    active boolean DEFAULT true NOT NULL,
    "expiresAt" date,
    "createdById" text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL,
    CONSTRAINT "GiftCard_balance_check" CHECK ((balance >= (0)::numeric)),
    CONSTRAINT "GiftCard_initialBalance_check" CHECK (("initialBalance" > (0)::numeric))
);


ALTER TABLE public."GiftCard" OWNER TO saleserp_app;

--
-- TOC entry 258 (class 1259 OID 25626)
-- Name: GiftCardTransaction; Type: TABLE; Schema: public; Owner: saleserp_app
--

CREATE TABLE public."GiftCardTransaction" (
    id text NOT NULL,
    "organizationId" text NOT NULL,
    "giftCardId" text NOT NULL,
    "orderId" text,
    "refundId" text,
    type public."GiftCardTransactionType" NOT NULL,
    "amountDelta" numeric(12,2) NOT NULL,
    "createdById" text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT "GiftCardTransaction_amountDelta_check" CHECK ((((type = 'REDEEM'::public."GiftCardTransactionType") AND ("amountDelta" < (0)::numeric)) OR ((type = ANY (ARRAY['ISSUE'::public."GiftCardTransactionType", 'REFUND'::public."GiftCardTransactionType"])) AND ("amountDelta" > (0)::numeric)))),
    CONSTRAINT "GiftCardTransaction_reference_check" CHECK ((((type = 'ISSUE'::public."GiftCardTransactionType") AND ("orderId" IS NULL) AND ("refundId" IS NULL)) OR ((type = 'REDEEM'::public."GiftCardTransactionType") AND ("orderId" IS NOT NULL) AND ("refundId" IS NULL)) OR ((type = 'REFUND'::public."GiftCardTransactionType") AND ("orderId" IS NULL) AND ("refundId" IS NOT NULL))))
);


ALTER TABLE public."GiftCardTransaction" OWNER TO saleserp_app;

--
-- TOC entry 262 (class 1259 OID 25773)
-- Name: InAppNotification; Type: TABLE; Schema: public; Owner: saleserp_app
--

CREATE TABLE public."InAppNotification" (
    id text NOT NULL,
    "organizationId" text NOT NULL,
    "storeId" text NOT NULL,
    "membershipId" text NOT NULL,
    type public."NotificationType" NOT NULL,
    "eventKey" text NOT NULL,
    title text NOT NULL,
    body text NOT NULL,
    href text NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "readAt" timestamp(3) without time zone,
    "emailAttemptAt" timestamp(3) without time zone,
    "emailSentAt" timestamp(3) without time zone,
    "emailSuppressedAt" timestamp(3) without time zone
);


ALTER TABLE public."InAppNotification" OWNER TO saleserp_app;

--
-- TOC entry 226 (class 1259 OID 24725)
-- Name: InventoryLevel; Type: TABLE; Schema: public; Owner: saleserp_app
--

CREATE TABLE public."InventoryLevel" (
    id text NOT NULL,
    "organizationId" text NOT NULL,
    "storeId" text NOT NULL,
    "variantId" text NOT NULL,
    quantity integer DEFAULT 0 NOT NULL,
    reserved integer DEFAULT 0 NOT NULL,
    "reorderPoint" integer DEFAULT 0 NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


ALTER TABLE public."InventoryLevel" OWNER TO saleserp_app;

--
-- TOC entry 227 (class 1259 OID 24735)
-- Name: InventoryMovement; Type: TABLE; Schema: public; Owner: saleserp_app
--

CREATE TABLE public."InventoryMovement" (
    id text NOT NULL,
    "organizationId" text NOT NULL,
    "storeId" text NOT NULL,
    "variantId" text NOT NULL,
    "createdById" text,
    type public."InventoryMovementType" NOT NULL,
    "quantityDelta" integer NOT NULL,
    reason text,
    reference text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public."InventoryMovement" OWNER TO saleserp_app;

--
-- TOC entry 250 (class 1259 OID 25423)
-- Name: InventoryReservation; Type: TABLE; Schema: public; Owner: saleserp_app
--

CREATE TABLE public."InventoryReservation" (
    id text NOT NULL,
    "organizationId" text NOT NULL,
    "storeId" text NOT NULL,
    "orderId" text NOT NULL,
    "variantId" text NOT NULL,
    quantity integer NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


ALTER TABLE public."InventoryReservation" OWNER TO saleserp_app;

--
-- TOC entry 229 (class 1259 OID 24751)
-- Name: Order; Type: TABLE; Schema: public; Owner: saleserp_app
--

CREATE TABLE public."Order" (
    id text NOT NULL,
    "organizationId" text NOT NULL,
    "storeId" text NOT NULL,
    "customerId" text,
    "createdById" text,
    number integer NOT NULL,
    status public."OrderStatus" DEFAULT 'DRAFT'::public."OrderStatus" NOT NULL,
    subtotal numeric(12,2) NOT NULL,
    "discountTotal" numeric(12,2) DEFAULT 0 NOT NULL,
    "taxTotal" numeric(12,2) DEFAULT 0 NOT NULL,
    total numeric(12,2) NOT NULL,
    currency text DEFAULT 'GHS'::text NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL,
    "registerShiftId" text,
    "taxRate" numeric(5,2) DEFAULT 0 NOT NULL,
    notes text,
    "promotionId" text,
    "promotionCode" text,
    "loyaltyPointsRedeemed" bigint DEFAULT 0 NOT NULL,
    "loyaltyPointsEarned" bigint DEFAULT 0 NOT NULL,
    "giftCardId" text,
    "giftCardRedeemed" numeric(12,2) DEFAULT 0 NOT NULL,
    "vatRate" numeric(5,2) DEFAULT 0 NOT NULL,
    "nhilRate" numeric(5,2) DEFAULT 0 NOT NULL,
    "getfundRate" numeric(5,2) DEFAULT 0 NOT NULL,
    "vatTotal" numeric(12,2) DEFAULT 0 NOT NULL,
    "nhilTotal" numeric(12,2) DEFAULT 0 NOT NULL,
    "getfundTotal" numeric(12,2) DEFAULT 0 NOT NULL,
    "taxComponentsRecorded" boolean DEFAULT false NOT NULL,
    CONSTRAINT "Order_giftCardRedeemed_check" CHECK ((("giftCardRedeemed" >= (0)::numeric) AND ("giftCardRedeemed" <= total) AND (("giftCardRedeemed" = (0)::numeric) OR ("giftCardId" IS NOT NULL)))),
    CONSTRAINT "Order_taxRate_check" CHECK ((("taxRate" >= (0)::numeric) AND ("taxRate" <= (100)::numeric)))
);


ALTER TABLE public."Order" OWNER TO saleserp_app;

--
-- TOC entry 230 (class 1259 OID 24763)
-- Name: OrderItem; Type: TABLE; Schema: public; Owner: saleserp_app
--

CREATE TABLE public."OrderItem" (
    id text NOT NULL,
    "orderId" text NOT NULL,
    "variantId" text,
    "productName" text NOT NULL,
    sku text NOT NULL,
    quantity integer NOT NULL,
    "unitPrice" numeric(12,2) NOT NULL,
    "lineTotal" numeric(12,2) NOT NULL,
    "discountAmount" numeric(12,2) DEFAULT 0 NOT NULL,
    "taxAmount" numeric(12,2) DEFAULT 0 NOT NULL,
    "taxTreatment" public."TaxTreatment" DEFAULT 'STANDARD'::public."TaxTreatment" NOT NULL,
    "vatAmount" numeric(12,2) DEFAULT 0 NOT NULL,
    "nhilAmount" numeric(12,2) DEFAULT 0 NOT NULL,
    "getfundAmount" numeric(12,2) DEFAULT 0 NOT NULL
);


ALTER TABLE public."OrderItem" OWNER TO saleserp_app;

--
-- TOC entry 219 (class 1259 OID 24661)
-- Name: Organization; Type: TABLE; Schema: public; Owner: saleserp_app
--

CREATE TABLE public."Organization" (
    id text NOT NULL,
    name text NOT NULL,
    slug text NOT NULL,
    "countryCode" text DEFAULT 'GH'::text NOT NULL,
    currency text DEFAULT 'GHS'::text NOT NULL,
    timezone text DEFAULT 'Africa/Accra'::text NOT NULL,
    "allowNegativeStock" boolean DEFAULT false NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL,
    "taxRate" numeric(5,2) DEFAULT 0 NOT NULL,
    CONSTRAINT "Organization_taxRate_check" CHECK ((("taxRate" >= (0)::numeric) AND ("taxRate" <= (100)::numeric)))
);


ALTER TABLE public."Organization" OWNER TO saleserp_app;

--
-- TOC entry 221 (class 1259 OID 24681)
-- Name: OrganizationMembership; Type: TABLE; Schema: public; Owner: saleserp_app
--

CREATE TABLE public."OrganizationMembership" (
    id text NOT NULL,
    "organizationId" text NOT NULL,
    "userId" text NOT NULL,
    role public."MembershipRole" DEFAULT 'CASHIER'::public."MembershipRole" NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public."OrganizationMembership" OWNER TO saleserp_app;

--
-- TOC entry 249 (class 1259 OID 25402)
-- Name: OrganizationStoreAssignment; Type: TABLE; Schema: public; Owner: saleserp_app
--

CREATE TABLE public."OrganizationStoreAssignment" (
    "organizationId" text NOT NULL,
    "membershipId" text NOT NULL,
    "storeId" text NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public."OrganizationStoreAssignment" OWNER TO saleserp_app;

--
-- TOC entry 269 (class 1259 OID 25949)
-- Name: OrganizationSubscription; Type: TABLE; Schema: public; Owner: saleserp_app
--

CREATE TABLE public."OrganizationSubscription" (
    "organizationId" text NOT NULL,
    kind public."OrganizationSubscriptionKind" NOT NULL,
    "expiresAt" timestamp(3) without time zone NOT NULL,
    "packageId" text,
    CONSTRAINT "OrganizationSubscription_package_check" CHECK ((((kind = 'TRIAL'::public."OrganizationSubscriptionKind") AND ("packageId" IS NULL)) OR ((kind = 'PAID'::public."OrganizationSubscriptionKind") AND ("packageId" IS NOT NULL))))
);


ALTER TABLE public."OrganizationSubscription" OWNER TO saleserp_app;

--
-- TOC entry 231 (class 1259 OID 24770)
-- Name: Payment; Type: TABLE; Schema: public; Owner: saleserp_app
--

CREATE TABLE public."Payment" (
    id text NOT NULL,
    "orderId" text NOT NULL,
    method public."PaymentMethod" NOT NULL,
    status public."PaymentStatus" DEFAULT 'PENDING'::public."PaymentStatus" NOT NULL,
    amount numeric(12,2) NOT NULL,
    provider text,
    "providerRef" text,
    "idempotencyKey" text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL,
    "cashReceived" numeric(12,2),
    "changeGiven" numeric(12,2)
);


ALTER TABLE public."Payment" OWNER TO saleserp_app;

--
-- TOC entry 265 (class 1259 OID 25866)
-- Name: PlatformAdmin; Type: TABLE; Schema: public; Owner: saleserp_app
--

CREATE TABLE public."PlatformAdmin" (
    "userId" text NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public."PlatformAdmin" OWNER TO saleserp_app;

--
-- TOC entry 266 (class 1259 OID 25874)
-- Name: PlatformAuditEvent; Type: TABLE; Schema: public; Owner: saleserp_app
--

CREATE TABLE public."PlatformAuditEvent" (
    id text NOT NULL,
    "actorId" text NOT NULL,
    "organizationId" text,
    action text NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    details jsonb
);


ALTER TABLE public."PlatformAuditEvent" OWNER TO saleserp_app;

--
-- TOC entry 251 (class 1259 OID 25448)
-- Name: PosRegister; Type: TABLE; Schema: public; Owner: saleserp_app
--

CREATE TABLE public."PosRegister" (
    id text NOT NULL,
    "organizationId" text NOT NULL,
    "storeId" text NOT NULL,
    name text NOT NULL,
    code text NOT NULL,
    active boolean DEFAULT true NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


ALTER TABLE public."PosRegister" OWNER TO saleserp_app;

--
-- TOC entry 252 (class 1259 OID 25471)
-- Name: PosRegisterAssignment; Type: TABLE; Schema: public; Owner: saleserp_app
--

CREATE TABLE public."PosRegisterAssignment" (
    "organizationId" text NOT NULL,
    "membershipId" text NOT NULL,
    "storeId" text NOT NULL,
    "registerId" text NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public."PosRegisterAssignment" OWNER TO saleserp_app;

--
-- TOC entry 224 (class 1259 OID 24707)
-- Name: Product; Type: TABLE; Schema: public; Owner: saleserp_app
--

CREATE TABLE public."Product" (
    id text NOT NULL,
    "organizationId" text NOT NULL,
    "categoryId" text,
    name text NOT NULL,
    description text,
    brand text,
    "archivedAt" timestamp(3) without time zone,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL,
    "taxTreatment" public."TaxTreatment" DEFAULT 'STANDARD'::public."TaxTreatment" NOT NULL
);


ALTER TABLE public."Product" OWNER TO saleserp_app;

--
-- TOC entry 253 (class 1259 OID 25498)
-- Name: ProductOption; Type: TABLE; Schema: public; Owner: saleserp_app
--

CREATE TABLE public."ProductOption" (
    id text NOT NULL,
    "organizationId" text NOT NULL,
    name text NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public."ProductOption" OWNER TO saleserp_app;

--
-- TOC entry 225 (class 1259 OID 24715)
-- Name: ProductVariant; Type: TABLE; Schema: public; Owner: saleserp_app
--

CREATE TABLE public."ProductVariant" (
    id text NOT NULL,
    "productId" text NOT NULL,
    sku text NOT NULL,
    barcode text,
    name text DEFAULT 'Default'::text NOT NULL,
    "unitPrice" numeric(12,2) NOT NULL,
    "costPrice" numeric(12,2),
    "trackInventory" boolean DEFAULT true NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL,
    "organizationId" text NOT NULL
);


ALTER TABLE public."ProductVariant" OWNER TO saleserp_app;

--
-- TOC entry 254 (class 1259 OID 25514)
-- Name: ProductVariantOption; Type: TABLE; Schema: public; Owner: saleserp_app
--

CREATE TABLE public."ProductVariantOption" (
    "organizationId" text NOT NULL,
    "variantId" text NOT NULL,
    "optionId" text NOT NULL,
    value text NOT NULL
);


ALTER TABLE public."ProductVariantOption" OWNER TO saleserp_app;

--
-- TOC entry 255 (class 1259 OID 25537)
-- Name: Promotion; Type: TABLE; Schema: public; Owner: saleserp_app
--

CREATE TABLE public."Promotion" (
    id text NOT NULL,
    "organizationId" text NOT NULL,
    name text NOT NULL,
    code text NOT NULL,
    type public."PromotionType" NOT NULL,
    value numeric(12,2) NOT NULL,
    "maxRedemptions" integer,
    "redemptionCount" integer DEFAULT 0 NOT NULL,
    active boolean DEFAULT true NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL,
    "minimumSubtotal" numeric(12,2) DEFAULT 0 NOT NULL,
    "startsOn" date,
    "endsOn" date
);


ALTER TABLE public."Promotion" OWNER TO saleserp_app;

--
-- TOC entry 259 (class 1259 OID 25676)
-- Name: PromotionProduct; Type: TABLE; Schema: public; Owner: saleserp_app
--

CREATE TABLE public."PromotionProduct" (
    "organizationId" text NOT NULL,
    "promotionId" text NOT NULL,
    "productId" text NOT NULL
);


ALTER TABLE public."PromotionProduct" OWNER TO saleserp_app;

--
-- TOC entry 237 (class 1259 OID 25007)
-- Name: PurchaseOrder; Type: TABLE; Schema: public; Owner: saleserp_app
--

CREATE TABLE public."PurchaseOrder" (
    id text NOT NULL,
    "organizationId" text NOT NULL,
    "storeId" text NOT NULL,
    "supplierId" text NOT NULL,
    number integer NOT NULL,
    status public."PurchaseOrderStatus" DEFAULT 'ORDERED'::public."PurchaseOrderStatus" NOT NULL,
    subtotal numeric(12,2) NOT NULL,
    "expectedAt" timestamp(3) without time zone,
    notes text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL,
    "nextFollowUpAt" timestamp(3) without time zone
);


ALTER TABLE public."PurchaseOrder" OWNER TO saleserp_app;

--
-- TOC entry 238 (class 1259 OID 25016)
-- Name: PurchaseOrderItem; Type: TABLE; Schema: public; Owner: saleserp_app
--

CREATE TABLE public."PurchaseOrderItem" (
    id text NOT NULL,
    "purchaseOrderId" text NOT NULL,
    "variantId" text NOT NULL,
    "productName" text NOT NULL,
    sku text NOT NULL,
    "orderedQuantity" integer NOT NULL,
    "receivedQuantity" integer DEFAULT 0 NOT NULL,
    "unitCost" numeric(12,2) NOT NULL,
    "lineTotal" numeric(12,2) NOT NULL
);


ALTER TABLE public."PurchaseOrderItem" OWNER TO saleserp_app;

--
-- TOC entry 243 (class 1259 OID 25196)
-- Name: Refund; Type: TABLE; Schema: public; Owner: saleserp_app
--

CREATE TABLE public."Refund" (
    id text NOT NULL,
    "organizationId" text NOT NULL,
    "storeId" text NOT NULL,
    "orderId" text NOT NULL,
    "registerShiftId" text,
    "createdById" text,
    amount numeric(12,2) NOT NULL,
    reason text NOT NULL,
    "idempotencyKey" text NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "cashRefundAmount" numeric(12,2) DEFAULT 0 NOT NULL,
    CONSTRAINT "Refund_amount_check" CHECK ((amount > (0)::numeric)),
    CONSTRAINT "Refund_cashRefundAmount_check" CHECK ((("cashRefundAmount" >= (0)::numeric) AND ("cashRefundAmount" <= amount)))
);


ALTER TABLE public."Refund" OWNER TO saleserp_app;

--
-- TOC entry 242 (class 1259 OID 25148)
-- Name: RegisterShift; Type: TABLE; Schema: public; Owner: saleserp_app
--

CREATE TABLE public."RegisterShift" (
    id text NOT NULL,
    "organizationId" text NOT NULL,
    "storeId" text NOT NULL,
    "openedById" text NOT NULL,
    "closedById" text,
    "openingCash" numeric(12,2) NOT NULL,
    "closingCash" numeric(12,2),
    "cashVariance" numeric(12,2),
    note text,
    "openedAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "closedAt" timestamp(3) without time zone,
    "expectedCash" numeric(12,2),
    "cashSales" numeric(12,2),
    "cashRefunds" numeric(12,2),
    "registerId" text NOT NULL,
    CONSTRAINT "RegisterShift_cash_reconciliation_check" CHECK (((("closedAt" IS NULL) AND ("expectedCash" IS NULL) AND ("cashSales" IS NULL) AND ("cashRefunds" IS NULL)) OR (("closedAt" IS NOT NULL) AND ("expectedCash" IS NOT NULL) AND ("cashSales" IS NOT NULL) AND ("cashRefunds" IS NOT NULL)))),
    CONSTRAINT "RegisterShift_close_fields_check" CHECK (((("closedAt" IS NULL) AND ("closedById" IS NULL) AND ("closingCash" IS NULL) AND ("cashVariance" IS NULL)) OR (("closedAt" IS NOT NULL) AND ("closedById" IS NOT NULL) AND ("closingCash" IS NOT NULL) AND ("cashVariance" IS NOT NULL)))),
    CONSTRAINT "RegisterShift_close_time_check" CHECK ((("closedAt" IS NULL) OR ("closedAt" >= "openedAt"))),
    CONSTRAINT "RegisterShift_closingCash_check" CHECK ((("closingCash" IS NULL) OR ("closingCash" >= (0)::numeric))),
    CONSTRAINT "RegisterShift_openingCash_check" CHECK (("openingCash" >= (0)::numeric))
);


ALTER TABLE public."RegisterShift" OWNER TO saleserp_app;

--
-- TOC entry 244 (class 1259 OID 25205)
-- Name: SaleReturn; Type: TABLE; Schema: public; Owner: saleserp_app
--

CREATE TABLE public."SaleReturn" (
    id text NOT NULL,
    "organizationId" text NOT NULL,
    "storeId" text NOT NULL,
    "orderId" text NOT NULL,
    "refundId" text NOT NULL,
    "createdById" text,
    reason text NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public."SaleReturn" OWNER TO saleserp_app;

--
-- TOC entry 245 (class 1259 OID 25213)
-- Name: SaleReturnItem; Type: TABLE; Schema: public; Owner: saleserp_app
--

CREATE TABLE public."SaleReturnItem" (
    id text NOT NULL,
    "saleReturnId" text NOT NULL,
    "orderItemId" text NOT NULL,
    quantity integer NOT NULL,
pg_dump: creating TABLE "public.Promotion"
pg_dump: creating TABLE "public.PromotionProduct"
pg_dump: creating TABLE "public.PurchaseOrder"
pg_dump: creating TABLE "public.PurchaseOrderItem"
pg_dump: creating TABLE "public.Refund"
pg_dump: creating TABLE "public.RegisterShift"
pg_dump: creating TABLE "public.SaleReturn"
pg_dump: creating TABLE "public.SaleReturnItem"
pg_dump: creating TABLE "public.Session"
pg_dump: creating TABLE "public.StockTransfer"
pg_dump: creating TABLE "public.Store"
pg_dump: creating TABLE "public.SubscriptionPackage"
pg_dump: creating TABLE "public.SubscriptionPayment"
pg_dump: creating TABLE "public.Supplier"
pg_dump: creating TABLE "public.SupplierCreditNote"
pg_dump: creating TABLE "public.SupplierFollowUp"
pg_dump: creating TABLE "public.SupplierInvoice"
pg_dump: creating TABLE "public.SupplierInvoicePayment"
pg_dump: creating TABLE "public.SupplierReturn"
pg_dump: creating TABLE "public.SupplierReturnItem"
pg_dump: creating TABLE "public.TaxRateSetting"
pg_dump: creating TABLE "public.User"
pg_dump: creating TABLE "public.VerificationToken"
pg_dump: creating TABLE "public._prisma_migrations"
pg_dump: processing data for table "public.Account"
pg_dump: dumping contents of table "public.Account"
pg_dump: processing data for table "public.AuditLog"
pg_dump: dumping contents of table "public.AuditLog"
    restocked boolean DEFAULT false NOT NULL,
    refunded numeric(12,2) NOT NULL,
    CONSTRAINT "SaleReturnItem_quantity_check" CHECK ((quantity > 0)),
    CONSTRAINT "SaleReturnItem_refunded_check" CHECK ((refunded >= (0)::numeric))
);


ALTER TABLE public."SaleReturnItem" OWNER TO saleserp_app;

--
-- TOC entry 234 (class 1259 OID 24794)
-- Name: Session; Type: TABLE; Schema: public; Owner: saleserp_app
--

CREATE TABLE public."Session" (
    "sessionToken" text NOT NULL,
    "userId" text NOT NULL,
    expires timestamp(3) without time zone NOT NULL
);


ALTER TABLE public."Session" OWNER TO saleserp_app;

--
-- TOC entry 239 (class 1259 OID 25056)
-- Name: StockTransfer; Type: TABLE; Schema: public; Owner: saleserp_app
--

CREATE TABLE public."StockTransfer" (
    id text NOT NULL,
    "organizationId" text NOT NULL,
    "fromStoreId" text NOT NULL,
    "toStoreId" text NOT NULL,
    "variantId" text NOT NULL,
    "createdById" text,
    quantity integer NOT NULL,
    reason text NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT "StockTransfer_quantity_check" CHECK ((quantity > 0)),
    CONSTRAINT "StockTransfer_stores_differ_check" CHECK (("fromStoreId" <> "toStoreId"))
);


ALTER TABLE public."StockTransfer" OWNER TO saleserp_app;

--
-- TOC entry 222 (class 1259 OID 24690)
-- Name: Store; Type: TABLE; Schema: public; Owner: saleserp_app
--

CREATE TABLE public."Store" (
    id text NOT NULL,
    "organizationId" text NOT NULL,
    name text NOT NULL,
    code text NOT NULL,
    address text,
    active boolean DEFAULT true NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


ALTER TABLE public."Store" OWNER TO saleserp_app;

--
-- TOC entry 267 (class 1259 OID 25894)
-- Name: SubscriptionPackage; Type: TABLE; Schema: public; Owner: saleserp_app
--

CREATE TABLE public."SubscriptionPackage" (
    id text NOT NULL,
    name text NOT NULL,
    features text[] NOT NULL,
    "maxStores" integer,
    "maxStaff" integer,
    "monthlyPrice" numeric(12,2),
    "annualPrice" numeric(12,2),
    "updatedAt" timestamp(3) without time zone NOT NULL,
    revision integer DEFAULT 0 NOT NULL,
    CONSTRAINT "SubscriptionPackage_annualPrice_check" CHECK ((("annualPrice" IS NULL) OR ("annualPrice" >= (0)::numeric))),
    CONSTRAINT "SubscriptionPackage_maxStaff_check" CHECK ((("maxStaff" IS NULL) OR ("maxStaff" > 0))),
    CONSTRAINT "SubscriptionPackage_maxStores_check" CHECK ((("maxStores" IS NULL) OR ("maxStores" > 0))),
    CONSTRAINT "SubscriptionPackage_monthlyPrice_check" CHECK ((("monthlyPrice" IS NULL) OR ("monthlyPrice" >= (0)::numeric)))
);


ALTER TABLE public."SubscriptionPackage" OWNER TO saleserp_app;

--
-- TOC entry 268 (class 1259 OID 25911)
-- Name: SubscriptionPayment; Type: TABLE; Schema: public; Owner: saleserp_app
--

CREATE TABLE public."SubscriptionPayment" (
    id text NOT NULL,
    "organizationId" text NOT NULL,
    "packageId" text NOT NULL,
    "packageName" text NOT NULL,
    "billingPeriod" public."SubscriptionBillingPeriod" NOT NULL,
    amount numeric(12,2) NOT NULL,
    currency text DEFAULT 'GHS'::text NOT NULL,
    reference text NOT NULL,
    "paidOn" date NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "recordedById" text NOT NULL,
    "voidedAt" timestamp(3) without time zone,
    "voidedById" text,
    "voidReason" text,
    "activatedAt" timestamp(3) without time zone,
    "activatedById" text,
    CONSTRAINT "SubscriptionPayment_activation_fields_check" CHECK ((("activatedAt" IS NULL) = ("activatedById" IS NULL))),
    CONSTRAINT "SubscriptionPayment_amount_check" CHECK ((amount > (0)::numeric)),
    CONSTRAINT "SubscriptionPayment_void_check" CHECK (((("voidedAt" IS NULL) AND ("voidedById" IS NULL) AND ("voidReason" IS NULL)) OR (("voidedAt" IS NOT NULL) AND ("voidedById" IS NOT NULL) AND ("voidReason" IS NOT NULL))))
);


ALTER TABLE public."SubscriptionPayment" OWNER TO saleserp_app;

--
-- TOC entry 236 (class 1259 OID 24980)
-- Name: Supplier; Type: TABLE; Schema: public; Owner: saleserp_app
--

CREATE TABLE public."Supplier" (
    id text NOT NULL,
    "organizationId" text NOT NULL,
    "businessName" text NOT NULL,
    "contactName" text,
    email text,
    phone text,
    address text,
    notes text,
    "archivedAt" timestamp(3) without time zone,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


ALTER TABLE public."Supplier" OWNER TO saleserp_app;

--
-- TOC entry 248 (class 1259 OID 25313)
-- Name: SupplierCreditNote; Type: TABLE; Schema: public; Owner: saleserp_app
--

CREATE TABLE public."SupplierCreditNote" (
    id text NOT NULL,
    "organizationId" text NOT NULL,
    "storeId" text NOT NULL,
    "supplierInvoiceId" text NOT NULL,
    "createdById" text,
    "creditNoteNumber" text NOT NULL,
    amount numeric(12,2) NOT NULL,
    reason text NOT NULL,
    "idempotencyKey" text NOT NULL,
    "issuedAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT "SupplierCreditNote_amount_check" CHECK ((amount > (0)::numeric))
);


ALTER TABLE public."SupplierCreditNote" OWNER TO saleserp_app;

--
-- TOC entry 260 (class 1259 OID 25709)
-- Name: SupplierFollowUp; Type: TABLE; Schema: public; Owner: saleserp_app
--

CREATE TABLE public."SupplierFollowUp" (
    id text NOT NULL,
    "organizationId" text NOT NULL,
    "storeId" text NOT NULL,
    "purchaseOrderId" text NOT NULL,
    "createdById" text,
    method public."SupplierContactMethod" NOT NULL,
    summary text NOT NULL,
    "contactedAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "followUpAt" timestamp(3) without time zone
);


ALTER TABLE public."SupplierFollowUp" OWNER TO saleserp_app;

--
-- TOC entry 246 (class 1259 OID 25293)
-- Name: SupplierInvoice; Type: TABLE; Schema: public; Owner: saleserp_app
--

CREATE TABLE public."SupplierInvoice" (
    id text NOT NULL,
    "organizationId" text NOT NULL,
    "storeId" text NOT NULL,
    "supplierId" text NOT NULL,
    "purchaseOrderId" text NOT NULL,
    "createdById" text,
    "invoiceNumber" text NOT NULL,
    amount numeric(12,2) NOT NULL,
    "invoiceDate" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "dueDate" timestamp(3) without time zone,
    note text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT "SupplierInvoice_amount_check" CHECK ((amount > (0)::numeric))
);


ALTER TABLE public."SupplierInvoice" OWNER TO saleserp_app;

--
-- TOC entry 247 (class 1259 OID 25303)
-- Name: SupplierInvoicePayment; Type: TABLE; Schema: public; Owner: saleserp_app
--

CREATE TABLE public."SupplierInvoicePayment" (
    id text NOT NULL,
    "organizationId" text NOT NULL,
    "storeId" text NOT NULL,
    "supplierInvoiceId" text NOT NULL,
    "createdById" text,
    amount numeric(12,2) NOT NULL,
    method public."PaymentMethod" NOT NULL,
    reference text,
    note text,
    "idempotencyKey" text NOT NULL,
    "paidAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT "SupplierInvoicePayment_amount_check" CHECK ((amount > (0)::numeric))
);


ALTER TABLE public."SupplierInvoicePayment" OWNER TO saleserp_app;

--
-- TOC entry 240 (class 1259 OID 25095)
-- Name: SupplierReturn; Type: TABLE; Schema: public; Owner: saleserp_app
--

CREATE TABLE public."SupplierReturn" (
    id text NOT NULL,
    "organizationId" text NOT NULL,
    "storeId" text NOT NULL,
    "purchaseOrderId" text NOT NULL,
    "createdById" text,
    reason text NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public."SupplierReturn" OWNER TO saleserp_app;

--
-- TOC entry 241 (class 1259 OID 25103)
-- Name: SupplierReturnItem; Type: TABLE; Schema: public; Owner: saleserp_app
--

CREATE TABLE public."SupplierReturnItem" (
    id text NOT NULL,
    "supplierReturnId" text NOT NULL,
    "purchaseOrderItemId" text NOT NULL,
    quantity integer NOT NULL,
    "unitCost" numeric(12,2) NOT NULL,
    CONSTRAINT "SupplierReturnItem_quantity_check" CHECK ((quantity > 0)),
    CONSTRAINT "SupplierReturnItem_unitCost_check" CHECK (("unitCost" >= (0)::numeric))
);


ALTER TABLE public."SupplierReturnItem" OWNER TO saleserp_app;

--
-- TOC entry 263 (class 1259 OID 25829)
-- Name: TaxRateSetting; Type: TABLE; Schema: public; Owner: saleserp_app
--

CREATE TABLE public."TaxRateSetting" (
    id text NOT NULL,
    "organizationId" text NOT NULL,
    component public."TaxComponent" NOT NULL,
    rate numeric(5,2) DEFAULT 0 NOT NULL,
    "effectiveFrom" date NOT NULL,
    "createdById" text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public."TaxRateSetting" OWNER TO saleserp_app;

--
-- TOC entry 220 (class 1259 OID 24673)
-- Name: User; Type: TABLE; Schema: public; Owner: saleserp_app
--

CREATE TABLE public."User" (
    id text NOT NULL,
    name text,
    email text NOT NULL,
    "emailVerified" timestamp(3) without time zone,
    image text,
    "passwordHash" text NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL,
    "sessionVersion" integer DEFAULT 0 NOT NULL
);


ALTER TABLE public."User" OWNER TO saleserp_app;

--
-- TOC entry 235 (class 1259 OID 24801)
-- Name: VerificationToken; Type: TABLE; Schema: public; Owner: saleserp_app
--

CREATE TABLE public."VerificationToken" (
    identifier text NOT NULL,
    token text NOT NULL,
    expires timestamp(3) without time zone NOT NULL
);


ALTER TABLE public."VerificationToken" OWNER TO saleserp_app;

--
-- TOC entry 218 (class 1259 OID 24577)
-- Name: _prisma_migrations; Type: TABLE; Schema: public; Owner: saleserp_app
--

CREATE TABLE public._prisma_migrations (
    id character varying(36) NOT NULL,
    checksum character varying(64) NOT NULL,
    finished_at timestamp with time zone,
    migration_name character varying(255) NOT NULL,
    logs text,
    rolled_back_at timestamp with time zone,
    started_at timestamp with time zone DEFAULT now() NOT NULL,
    applied_steps_count integer DEFAULT 0 NOT NULL
);


ALTER TABLE public._prisma_migrations OWNER TO saleserp_app;

--
-- TOC entry 4242 (class 0 OID 24787)
-- Dependencies: 233
-- Data for Name: Account; Type: TABLE DATA; Schema: public; Owner: saleserp_app
--

COPY public."Account" ("userId", type, provider, "providerAccountId", refresh_token, access_token, expires_at, token_type, scope, id_token, session_state) FROM stdin;
\.


--
-- TOC entry 4241 (class 0 OID 24779)
-- Dependencies: 232
-- Data for Name: AuditLog; Type: TABLE DATA; Schema: public; Owner: saleserp_app
--

COPY public."AuditLog" (id, "organizationId", "actorId", action, "entityType", "entityId", details, "createdAt") FROM stdin;
cmwahq9cl000g01mkqqgvpaiz	cmwahq7xb000701mkcfcdzwd8	cmwahq7x1000601mkrnnbiopi	product.created	Product	cmwahq9bw000c01mkyqojwqhc	{"sku": "E2E-1794303081300-POS-DESKTOP", "storeId": "cmwahq7xj000901mkz86uiqr5", "initialStock": 10}	2026-11-10 09:31:25.269
cmwahq9sr000i01mkqi91q8gr	cmwahq7xb000701mkcfcdzwd8	cmwahq7x1000601mkrnnbiopi	register_shift.opened	RegisterShift	cmwahq9sh000h01mkpu3awe47	{"note": null, "storeId": "cmwahq7xj000901mkz86uiqr5", "openingCash": "0"}	2026-11-10 09:31:25.851
cmwahqagk000m01mkyh4xl36m	cmwahq7xb000701mkcfcdzwd8	cmwahq7x1000601mkrnnbiopi	pos.draft_created	Order	cmwahqag0000j01mk3gkr0el7	{"total": "25.00", "number": 1, "lineCount": 1, "promotionCode": null, "loyaltyPointsRedeemed": 0}	2026-11-10 09:31:26.708
cmwahqal9000p01mkwp0c4qim	cmwahq7xb000701mkcfcdzwd8	cmwahq7x1000601mkrnnbiopi	pos.sale_completed	Order	cmwahqag0000j01mk3gkr0el7	{"total": "25", "number": 1, "shiftId": "cmwahq9sh000h01mkpu3awe47", "giftCardId": null, "changeGiven": "0", "cashReceived": "25", "cashPaymentId": "cmwahqal1000o01mkxmw4mvmu", "giftCardRedeemed": "0", "loyaltyPointsEarned": 0, "loyaltyPointsRedeemed": 0}	2026-11-10 09:31:26.877
cmwahqcpy001001mkeiiv5xu0	cmwahqbdd000r01mkhhtzbprt	cmwahqbdc000q01mkwmkux8uf	product.created	Product	cmwahqcpr000w01mknjijx211	{"sku": "E2E-1794303087244-OFFLINE-DESKTOP", "storeId": "cmwahqbdf000t01mkwfx3mvy9", "initialStock": 5}	2026-11-10 09:31:29.638
cmwahqcx9001201mk7hgmdx6k	cmwahqbdd000r01mkhhtzbprt	cmwahqbdc000q01mkwmkux8uf	register_shift.opened	RegisterShift	cmwahqcx7001101mkrobjem06	{"note": null, "storeId": "cmwahqbdf000t01mkwfx3mvy9", "openingCash": "0"}	2026-11-10 09:31:29.901
cmwahqgyd001d01mkq2f4d3ao	cmwahqfss001401mkz6brfi77	cmwahqfsr001301mk4m1ybsl1	product.created	Product	cmwahqgy3001901mkgy2i2t65	{"sku": "E2E-1794303092734-RETAIL-DESKTOP", "storeId": "cmwahqfst001601mksa4f98lc", "initialStock": 3}	2026-11-10 09:31:35.125
cmwahqhhz001f01mkevadxd9w	cmwahqfss001401mkz6brfi77	cmwahqfsr001301mk4m1ybsl1	promotion.created	Promotion	cmwahqhhu001e01mk6m67xgs5	{"code": "E2E1794303092734RETAILDESKTOP", "type": "PERCENTAGE", "value": "10", "endsOn": null, "startsOn": null, "productIds": [], "maxRedemptions": null, "minimumSubtotal": "0"}	2026-11-10 09:31:35.831
cmwahr5zy001n01mkwdv8hi8r	cmwahr4s0001h01mkysk1g2tj	cmwahr4rx001g01mky6l3xekq	supplier.created	Supplier	cmwahr5zw001m01mkvus947gz	\N	2026-11-10 09:32:07.582
cmwahr68c001s01mkzjp81ps9	cmwahr4s0001h01mkysk1g2tj	cmwahr4rx001g01mky6l3xekq	product.created	Product	cmwahr686001o01mke62x1v9b	{"sku": "E2E-1794303124580-BUY-DESKTOP", "storeId": "cmwahr4s2001j01mkw0h53qo7", "initialStock": 5}	2026-11-10 09:32:07.884
cmwahr6iv001v01mkafsr6dxi	cmwahr4s0001h01mkysk1g2tj	cmwahr4rx001g01mky6l3xekq	purchase_order.created	PurchaseOrder	cmwahr6is001t01mk612nmr6c	{"number": 1, "subtotal": "160", "lineCount": 1, "supplierId": "cmwahr5zw001m01mkvus947gz"}	2026-11-10 09:32:08.263
cmwahr6ob001y01mkggp65di1	cmwahr4s0001h01mkysk1g2tj	cmwahr4rx001g01mky6l3xekq	purchase_order.received	PurchaseOrder	cmwahr6is001t01mk612nmr6c	{"number": 1, "receivedLines": 1}	2026-11-10 09:32:08.459
cmwahr6uv002001mksahb9ot9	cmwahr4s0001h01mkysk1g2tj	cmwahr4rx001g01mky6l3xekq	supplier_invoice.recorded	SupplierInvoice	cmwahr6ut001z01mki7l4uwx8	{"note": null, "amount": "160", "dueDate": null, "supplierId": "cmwahr5zw001m01mkvus947gz", "invoiceDate": "2026-11-10T00:00:00.000Z", "invoiceNumber": "INV-1794303124580-BUY-DESKTOP", "purchaseOrderId": "cmwahr6is001t01mk612nmr6c", "purchaseOrderNumber": 1}	2026-11-10 09:32:08.695
cmwahreru002b01mko9oyeu1z	cmwahrdgb002201mk0v5dwnm1	cmwahrdg9002101mkeapg6xha	product.created	Product	cmwahrern002701mko75jypqc	{"sku": "E2E-1794303136295-POS-MOBILE", "storeId": "cmwahrdgd002401mkr3nmk74u", "initialStock": 10}	2026-11-10 09:32:18.954
cmwahreyr002d01mkn3fgl5mw	cmwahrdgb002201mk0v5dwnm1	cmwahrdg9002101mkeapg6xha	register_shift.opened	RegisterShift	cmwahreyq002c01mk6q3pkeky	{"note": null, "storeId": "cmwahrdgd002401mkr3nmk74u", "openingCash": "0"}	2026-11-10 09:32:19.203
cmwahrf9y002h01mk881fjlej	cmwahrdgb002201mk0v5dwnm1	cmwahrdg9002101mkeapg6xha	pos.draft_created	Order	cmwahrf9s002e01mkt4wne150	{"total": "25.00", "number": 1, "lineCount": 1, "promotionCode": null, "loyaltyPointsRedeemed": 0}	2026-11-10 09:32:19.606
cmwahrfdj002k01mknjelknz8	cmwahrdgb002201mk0v5dwnm1	cmwahrdg9002101mkeapg6xha	pos.sale_completed	Order	cmwahrf9s002e01mkt4wne150	{"total": "25", "number": 1, "shiftId": "cmwahreyq002c01mk6q3pkeky", "giftCardId": null, "changeGiven": "0", "cashReceived": "25", "cashPaymentId": "cmwahrfdg002j01mkr6g68jrl", "giftCardRedeemed": "0", "loyaltyPointsEarned": 0, "loyaltyPointsRedeemed": 0}	2026-11-10 09:32:19.735
cmwahrgvl002v01mk0gl5p3ce	cmwahrfxv002m01mk8ckutzvx	cmwahrfxu002l01mk0wtk9j4g	product.created	Product	cmwahrgvh002r01mk4kdnxrty	{"sku": "E2E-1794303139944-OFFLINE-MOBILE", "storeId": "cmwahrfxx002o01mkidqaft0w", "initialStock": 5}	2026-11-10 09:32:21.681
cmwahrh23002x01mkcahf2k63	cmwahrfxv002m01mk8ckutzvx	cmwahrfxu002l01mk0wtk9j4g	register_shift.opened	RegisterShift	cmwahrh22002w01mktaaz07oh	{"note": null, "storeId": "cmwahrfxx002o01mkidqaft0w", "openingCash": "0"}	2026-11-10 09:32:21.915
cmwahrl27003801mkpz4a7hed	cmwahrjuu002z01mktakod19x	cmwahrjus002y01mkaona9cfq	product.created	Product	cmwahrl22003401mkgsl7kdjw	{"sku": "E2E-1794303144044-RETAIL-MOBILE", "storeId": "cmwahrjux003101mk568coob7", "initialStock": 3}	2026-11-10 09:32:27.103
cmwahrlar003a01mk0p22a6cj	cmwahrjuu002z01mktakod19x	cmwahrjus002y01mkaona9cfq	promotion.created	Promotion	cmwahrlao003901mk39z6197p	{"code": "E2E1794303144044RETAILMOBILE", "type": "PERCENTAGE", "value": "10", "endsOn": null, "startsOn": null, "productIds": [], "maxRedemptions": null, "minimumSubtotal": "0"}	2026-11-10 09:32:27.411
cmwahs9go003i01mkc170ll0p	cmwahs8au003c01mk3zdskrl9	cmwahs8ar003b01mk1kxlbf91	supplier.created	Supplier	cmwahs9gn003h01mkjr93y2ws	\N	2026-11-10 09:32:58.728
cmwahs9pm003n01mk3v2357kf	cmwahs8au003c01mk3zdskrl9	cmwahs8ar003b01mk1kxlbf91	product.created	Product	cmwahs9pe003j01mky2cerjn4	{"sku": "E2E-1794303175701-BUY-MOBILE", "storeId": "cmwahs8ay003e01mk81y69crt", "initialStock": 5}	2026-11-10 09:32:59.05
cmwahs9zk003q01mkaue2m7z2	cmwahs8au003c01mk3zdskrl9	cmwahs8ar003b01mk1kxlbf91	purchase_order.created	PurchaseOrder	cmwahs9zg003o01mk6nh5id99	{"number": 1, "subtotal": "160", "lineCount": 1, "supplierId": "cmwahs9gn003h01mkjr93y2ws"}	2026-11-10 09:32:59.408
cmwahsa6l003t01mkuvourgr1	cmwahs8au003c01mk3zdskrl9	cmwahs8ar003b01mk1kxlbf91	purchase_order.received	PurchaseOrder	cmwahs9zg003o01mk6nh5id99	{"number": 1, "receivedLines": 1}	2026-11-10 09:32:59.661
cmwahsaeb003v01mkkojdhlqq	cmwahs8au003c01mk3zdskrl9	cmwahs8ar003b01mk1kxlbf91	supplier_invoice.recorded	SupplierInvoice	cmwahsae8003u01mkxfw3qjv4	{"note": null, "amount": "160", "dueDate": null, "supplierId": "cmwahs9gn003h01mkjr93y2ws", "invoiceDate": "2026-11-10T00:00:00.000Z", "invoiceNumber": "INV-1794303175701-BUY-MOBILE", "purchaseOrderId": "cmwahs9zg003o01mk6nh5id99", "purchaseOrderNumber": 1}	2026-11-10 09:32:59.939
cmwahwmwq004601mku5kzg7pr	cmwahwlgx003x01mkelb94jdu	cmwahwlgo003w01mkm1jx2z3b	product.created	Product	cmwahwmwa004201mkr4s8nn0l	{"sku": "E2E-1794303379078-POS-DESKTOP", "storeId": "cmwahwlh1003z01mk5k8szpbb", "initialStock": 10}	2026-11-10 09:36:22.778
cmwahwnbi004801mkvz2a7gsy	cmwahwlgx003x01mkelb94jdu	cmwahwlgo003w01mkm1jx2z3b	register_shift.opened	RegisterShift	cmwahwnbf004701mk8npbdivf	{"note": null, "storeId": "cmwahwlh1003z01mk5k8szpbb", "openingCash": "0"}	2026-11-10 09:36:23.31
cmwahwnru004c01mkue1y9jr2	cmwahwlgx003x01mkelb94jdu	cmwahwlgo003w01mkm1jx2z3b	pos.draft_created	Order	cmwahwnrf004901mkznupjm4d	{"total": "25.00", "number": 1, "lineCount": 1, "promotionCode": null, "loyaltyPointsRedeemed": 0}	2026-11-10 09:36:23.898
cmwahwnwa004f01mkw3vzzxe7	cmwahwlgx003x01mkelb94jdu	cmwahwlgo003w01mkm1jx2z3b	pos.sale_completed	Order	cmwahwnrf004901mkznupjm4d	{"total": "25", "number": 1, "shiftId": "cmwahwnbf004701mk8npbdivf", "giftCardId": null, "changeGiven": "0", "cashReceived": "25", "cashPaymentId": "cmwahwnw5004e01mk17zqs787", "giftCardRedeemed": "0", "loyaltyPointsEarned": 0, "loyaltyPointsRedeemed": 0}	2026-11-10 09:36:24.058
cmwahwq2h004q01mkttgog90i	cmwahwoqy004h01mkosccptw3	cmwahwoqx004g01mk927j3e0z	product.created	Product	cmwahwq29004m01mkf3y20sgp	{"sku": "E2E-1794303384477-OFFLINE-DESKTOP", "storeId": "cmwahwor0004j01mkmetx240m", "initialStock": 5}	2026-11-10 09:36:26.873
cmwahwq9q004s01mka87c9axt	cmwahwoqy004h01mkosccptw3	cmwahwoqx004g01mk927j3e0z	register_shift.opened	RegisterShift	cmwahwq9o004r01mk2r01a2dh	{"note": null, "storeId": "cmwahwor0004j01mkmetx240m", "openingCash": "0"}	2026-11-10 09:36:27.134
cmwahwqmz004w01mkffjackzi	cmwahwoqy004h01mkosccptw3	cmwahwoqx004g01mk927j3e0z	pos.draft_created	Order	cmwahwqmr004t01mkkylnez2l	{"total": "7.50", "number": 1, "lineCount": 1, "promotionCode": null, "loyaltyPointsRedeemed": 0}	2026-11-10 09:36:27.611
cmwahwqqx004z01mkhkvcn3xu	cmwahwoqy004h01mkosccptw3	cmwahwoqx004g01mk927j3e0z	pos.sale_completed	Order	cmwahwqmr004t01mkkylnez2l	{"total": "7.5", "number": 1, "shiftId": "cmwahwq9o004r01mk2r01a2dh", "giftCardId": null, "changeGiven": "0", "cashReceived": "7.5", "cashPaymentId": "cmwahwqqw004y01mkc1mymys0", "giftCardRedeemed": "0", "loyaltyPointsEarned": 0, "loyaltyPointsRedeemed": 0}	2026-11-10 09:36:27.753
cmwahwssp005a01mkj8eqvhb9	cmwahwr8z005101mksvhxw7ha	cmwahwr8y005001mk881edqoj	product.created	Product	cmwahwssg005601mkakoobinn	{"sku": "E2E-1794303387886-RETAIL-DESKTOP", "storeId": "cmwahwr91005301mk3rn80y98", "initialStock": 3}	2026-11-10 09:36:30.409
cmwahwt5u005c01mktj371hpw	cmwahwr8z005101mksvhxw7ha	cmwahwr8y005001mk881edqoj	promotion.created	Promotion	cmwahwt5r005b01mk3h9ytftf	{"code": "E2E1794303387886RETAILDESKTOP", "type": "PERCENTAGE", "value": "10", "endsOn": null, "startsOn": null, "productIds": [], "maxRedemptions": null, "minimumSubtotal": "0"}	2026-11-10 09:36:30.882
cmwahxhoi005k01mktfizdcby	cmwahxgjq005e01mk1jh3ytrw	cmwahxgjo005d01mkcqo1kgsh	supplier.created	Supplier	cmwahxhoh005j01mk5ruvzs4d	\N	2026-11-10 09:37:02.658
cmwahxhxs005p01mkyvssx039	cmwahxgjq005e01mk1jh3ytrw	cmwahxgjo005d01mkcqo1kgsh	product.created	Product	cmwahxhxm005l01mkgfgdc5x8	{"sku": "E2E-1794303419701-BUY-DESKTOP", "storeId": "cmwahxgjt005g01mk2foi7l07", "initialStock": 5}	2026-11-10 09:37:02.992
cmwahxi7u005s01mk6p6k5roo	cmwahxgjq005e01mk1jh3ytrw	cmwahxgjo005d01mkcqo1kgsh	purchase_order.created	PurchaseOrder	cmwahxi7q005q01mk4fcciqqz	{"number": 1, "subtotal": "160", "lineCount": 1, "supplierId": "cmwahxhoh005j01mk5ruvzs4d"}	2026-11-10 09:37:03.354
cmwahxic9005v01mkujej897g	cmwahxgjq005e01mk1jh3ytrw	cmwahxgjo005d01mkcqo1kgsh	purchase_order.received	PurchaseOrder	cmwahxi7q005q01mk4fcciqqz	{"number": 1, "receivedLines": 1}	2026-11-10 09:37:03.513
cmwahxiji005x01mkr1qw0ohz	cmwahxgjq005e01mk1jh3ytrw	cmwahxgjo005d01mkcqo1kgsh	supplier_invoice.recorded	SupplierInvoice	cmwahxijg005w01mkj64c4j98	{"note": null, "amount": "160", "dueDate": null, "supplierId": "cmwahxhoh005j01mk5ruvzs4d", "invoiceDate": "2026-11-10T00:00:00.000Z", "invoiceNumber": "INV-1794303419701-BUY-DESKTOP", "purchaseOrderId": "cmwahxi7q005q01mk4fcciqqz", "purchaseOrderNumber": 1}	2026-11-10 09:37:03.774
cmwahxio4006101mk0ppgewws	cmwahxgjq005e01mk1jh3ytrw	cmwahxgjo005d01mkcqo1kgsh	supplier_return.created	SupplierReturn	cmwahxinz005y01mk6706qxwb	{"reason": "E2E damaged supplier stock", "quantity": 1, "unitCost": "8", "purchaseOrderId": "cmwahxi7q005q01mk4fcciqqz", "purchaseOrderItemId": "cmwahxi7s005r01mkank0vmcq", "purchaseOrderNumber": 1}	2026-11-10 09:37:03.94
cmwahxj0q006401mkbyjkpibf	cmwahxgjq005e01mk1jh3ytrw	cmwahxgjo005d01mkcqo1kgsh	purchase_order.created	PurchaseOrder	cmwahxj0l006201mklq23hfgh	{"number": 2, "subtotal": "0", "lineCount": 1, "supplierId": "cmwahxhoh005j01mk5ruvzs4d"}	2026-11-10 09:37:04.394
cmwahxjae006501mkiq47gmur	cmwahxgjq005e01mk1jh3ytrw	cmwahxgjo005d01mkcqo1kgsh	purchase_order.cancelled	PurchaseOrder	cmwahxj0l006201mklq23hfgh	{"number": 2}	2026-11-10 09:37:04.742
cmwahxjlb006701mkuj3vowwm	cmwahxgjq005e01mk1jh3ytrw	cmwahxgjo005d01mkcqo1kgsh	register_shift.opened	RegisterShift	cmwahxjla006601mk1cm76ev8	{"note": null, "storeId": "cmwahxgjt005g01mk2foi7l07", "openingCash": "0"}	2026-11-10 09:37:05.135
cmwahxk5d006b01mkw6d3s9cz	cmwahxgjq005e01mk1jh3ytrw	cmwahxgjo005d01mkcqo1kgsh	pos.draft_created	Order	cmwahxk4y006801mkwflc9raf	{"total": "25.00", "number": 1, "lineCount": 1, "promotionCode": null, "loyaltyPointsRedeemed": 0}	2026-11-10 09:37:05.857
cmwahxk9v006e01mkb38wu4sl	cmwahxgjq005e01mk1jh3ytrw	cmwahxgjo005d01mkcqo1kgsh	pos.sale_completed	Order	cmwahxk4y006801mkwflc9raf	{"total": "25", "number": 1, "shiftId": "cmwahxjla006601mk1cm76ev8", "giftCardId": null, "changeGiven": "0", "cashReceived": "25", "cashPaymentId": "cmwahxk9r006d01mk3b2frj3u", "giftCardRedeemed": "0", "loyaltyPointsEarned": 0, "loyaltyPointsRedeemed": 0}	2026-11-10 09:37:06.019
cmwaibh47000a01pgvvojnxw3	cmwaibfot000101pgxf3f38z0	cmwaibfon000001pggm05pspr	product.created	Product	cmwaibh3g000601pglznr4xh9	{"sku": "E2E-1794304071149-POS-DESKTOP", "storeId": "cmwaibfp1000301pgh7jnowg3", "initialStock": 10}	2026-11-10 09:47:55.111
cmwaibhlm000c01pga86x3jrn	cmwaibfot000101pgxf3f38z0	cmwaibfon000001pggm05pspr	register_shift.opened	RegisterShift	cmwaibhli000b01pg465cczzk	{"note": null, "storeId": "cmwaibfp1000301pgh7jnowg3", "openingCash": "0"}	2026-11-10 09:47:55.738
cmwaibiaj000g01pg3ddti7pz	cmwaibfot000101pgxf3f38z0	cmwaibfon000001pggm05pspr	pos.draft_created	Order	cmwaibi9w000d01pgdu09fwtc	{"total": "25.00", "number": 1, "lineCount": 1, "promotionCode": null, "loyaltyPointsRedeemed": 0}	2026-11-10 09:47:56.635
cmwaibihx000j01pg28dkdhuc	cmwaibfot000101pgxf3f38z0	cmwaibfon000001pggm05pspr	pos.sale_completed	Order	cmwaibi9w000d01pgdu09fwtc	{"total": "25", "number": 1, "shiftId": "cmwaibhli000b01pg465cczzk", "giftCardId": null, "changeGiven": "0", "cashReceived": "25", "cashPaymentId": "cmwaibihp000i01pg0ji9ilnv", "giftCardRedeemed": "0", "loyaltyPointsEarned": 0, "loyaltyPointsRedeemed": 0}	2026-11-10 09:47:56.901
cmwaibkmn000u01pg4lgz9vir	cmwaibjce000l01pg4sbb6oms	cmwaibjcb000k01pgp9w783uc	product.created	Product	cmwaibkmh000q01pgsy1qtqg7	{"sku": "E2E-1794304077271-OFFLINE-DESKTOP", "storeId": "cmwaibjcj000n01pgmbf231cu", "initialStock": 5}	2026-11-10 09:47:59.663
cmwaigfb4005601pg9759pbuj	cmwaigc75004f01pg3es7l5jl	cmwaigc75004e01pgbcnzn5hg	purchase_order.cancelled	PurchaseOrder	cmwaigf5d005301pga6soj3r2	{"number": 2}	2026-11-10 09:51:46.048
cmwaibkt4000w01pgn1t9suyk	cmwaibjce000l01pg4sbb6oms	cmwaibjcb000k01pgp9w783uc	register_shift.opened	RegisterShift	cmwaibkt3000v01pgv4kh4kqw	{"note": null, "storeId": "cmwaibjcj000n01pgmbf231cu", "openingCash": "0"}	2026-11-10 09:47:59.896
cmwaibl8g001001pgbdl82h3m	cmwaibjce000l01pg4sbb6oms	cmwaibjcb000k01pgp9w783uc	pos.draft_created	Order	cmwaibl86000x01pg2af64awd	{"total": "7.50", "number": 1, "lineCount": 1, "promotionCode": null, "loyaltyPointsRedeemed": 0}	2026-11-10 09:48:00.448
cmwaiblc0001301pg2vgduyj8	cmwaibjce000l01pg4sbb6oms	cmwaibjcb000k01pgp9w783uc	pos.sale_completed	Order	cmwaibl86000x01pg2af64awd	{"total": "7.5", "number": 1, "shiftId": "cmwaibkt3000v01pgv4kh4kqw", "giftCardId": null, "changeGiven": "0", "cashReceived": "7.5", "cashPaymentId": "cmwaiblby001201pgxn1g8s25", "giftCardRedeemed": "0", "loyaltyPointsEarned": 0, "loyaltyPointsRedeemed": 0}	2026-11-10 09:48:00.576
cmwaibmtf001e01pgzqdhvd83	cmwaiblve001501pgbepc1136	cmwaiblvd001401pgwto8faaw	product.created	Product	cmwaibmt8001a01pgtf1d1l5h	{"sku": "E2E-1794304080732-RETAIL-DESKTOP", "storeId": "cmwaiblvf001701pg6o5pqii3", "initialStock": 3}	2026-11-10 09:48:02.499
cmwaibn2t001g01pg5aols0rw	cmwaiblve001501pgbepc1136	cmwaiblvd001401pgwto8faaw	promotion.created	Promotion	cmwaibn2p001f01pgt3r0aq2s	{"code": "E2E1794304080732RETAILDESKTOP", "type": "PERCENTAGE", "value": "10", "endsOn": null, "startsOn": null, "productIds": [], "maxRedemptions": null, "minimumSubtotal": "0"}	2026-11-10 09:48:02.837
cmwaibnav001j01pgaitmf2i9	cmwaiblve001501pgbepc1136	cmwaiblvd001401pgwto8faaw	gift_card.issued	GiftCard	cmwaibnap001h01pgafbn9l7o	{"lastFour": "F257", "expiresAt": null, "initialBalance": "5"}	2026-11-10 09:48:03.127
cmwaibngt001l01pguwzxro9x	cmwaiblve001501pgbepc1136	cmwaiblvd001401pgwto8faaw	register_shift.opened	RegisterShift	cmwaibngs001k01pgcurzuzpx	{"note": null, "storeId": "cmwaiblvf001701pg6o5pqii3", "openingCash": "0"}	2026-11-10 09:48:03.342
cmwaibnt6001p01pg4udhgff3	cmwaiblve001501pgbepc1136	cmwaiblvd001401pgwto8faaw	pos.draft_created	Order	cmwaibnsy001m01pgcki84lae	{"total": "180.00", "number": 1, "lineCount": 1, "promotionCode": "E2E1794304080732RETAILDESKTOP", "loyaltyPointsRedeemed": 0}	2026-11-10 09:48:03.786
cmwaibo6b001x01pg9z0ktiq2	cmwaiblve001501pgbepc1136	cmwaiblvd001401pgwto8faaw	pos.refund_issued	Order	cmwaibnsy001m01pgcki84lae	{"amount": "10", "number": 1, "reason": "E2E partial refund", "shiftId": "cmwaibngs001k01pgcurzuzpx", "cashRefundAmount": "9.73", "giftCardRefundAmount": "0.27"}	2026-11-10 09:48:04.259
cmwaibnwn001u01pgc7gqjny1	cmwaiblve001501pgbepc1136	cmwaiblvd001401pgwto8faaw	pos.sale_completed	Order	cmwaibnsy001m01pgcki84lae	{"total": "180", "number": 1, "shiftId": "cmwaibngs001k01pgcurzuzpx", "giftCardId": "cmwaibnap001h01pgafbn9l7o", "changeGiven": "0", "cashReceived": "175", "cashPaymentId": "cmwaibnwk001t01pgsfgoz0o5", "giftCardRedeemed": "5", "loyaltyPointsEarned": 0, "loyaltyPointsRedeemed": 0}	2026-11-10 09:48:03.911
cmwaiboe9002301pg5rxyjvp5	cmwaiblve001501pgbepc1136	cmwaiblvd001401pgwto8faaw	pos.sale_return_processed	SaleReturn	cmwaiboe1002001pgxm71pv7q	{"items": [{"itemId": "cmwaibnsz001n01pgrsozecb8", "quantity": 1, "refunded": "90.00", "restocked": true}], "reason": "E2E returned item", "orderId": "cmwaibnsy001m01pgcki84lae", "orderNumber": 1, "refundAmount": "90", "cashRefundAmount": "87.5", "giftCardRefundAmount": "2.5"}	2026-11-10 09:48:04.545
cmwaig4el002k01pgy4he1fml	cmwaig35a002b01pgf3gtnedg	cmwaig359002a01pgt2arwo9p	product.created	Product	cmwaig4eh002g01pgir9ij417	{"sku": "E2E-1794304289482-POS-DESKTOP", "storeId": "cmwaig35b002d01pgwo7pazh8", "initialStock": 10}	2026-11-10 09:51:31.917
cmwaig4ml002m01pgcwblbnct	cmwaig35a002b01pgf3gtnedg	cmwaig359002a01pgt2arwo9p	register_shift.opened	RegisterShift	cmwaig4mj002l01pgw7pjqbrt	{"note": null, "storeId": "cmwaig35b002d01pgwo7pazh8", "openingCash": "0"}	2026-11-10 09:51:32.205
cmwaig4wz002q01pg23wlckax	cmwaig35a002b01pgf3gtnedg	cmwaig359002a01pgt2arwo9p	pos.draft_created	Order	cmwaig4wp002n01pg57ilht0t	{"total": "25.00", "number": 1, "lineCount": 1, "promotionCode": null, "loyaltyPointsRedeemed": 0}	2026-11-10 09:51:32.579
cmwaig508002t01pgmvt8z0ao	cmwaig35a002b01pgf3gtnedg	cmwaig359002a01pgt2arwo9p	pos.sale_completed	Order	cmwaig4wp002n01pg57ilht0t	{"total": "25", "number": 1, "shiftId": "cmwaig4mj002l01pgw7pjqbrt", "giftCardId": null, "changeGiven": "0", "cashReceived": "25", "cashPaymentId": "cmwaig505002s01pgbjqxkcf3", "giftCardRedeemed": "0", "loyaltyPointsEarned": 0, "loyaltyPointsRedeemed": 0}	2026-11-10 09:51:32.696
cmwaig6ky003401pgj15bhu6g	cmwaig5mp002v01pgxqnw6q8w	cmwaig5mn002u01pg6zf6i1ej	product.created	Product	cmwaig6kr003001pgow08wbo2	{"sku": "E2E-1794304292963-OFFLINE-DESKTOP", "storeId": "cmwaig5mq002x01pgpewvbitd", "initialStock": 5}	2026-11-10 09:51:34.738
cmwaig6s7003601pg74pouald	cmwaig5mp002v01pgxqnw6q8w	cmwaig5mn002u01pg6zf6i1ej	register_shift.opened	RegisterShift	cmwaig6s6003501pg2kjm0pus	{"note": null, "storeId": "cmwaig5mq002x01pgpewvbitd", "openingCash": "0"}	2026-11-10 09:51:34.999
cmwaig7lk003a01pgg97ukvzk	cmwaig5mp002v01pgxqnw6q8w	cmwaig5mn002u01pg6zf6i1ej	pos.draft_created	Order	cmwaig7kk003701pgotdqyzm5	{"total": "7.50", "number": 1, "lineCount": 1, "promotionCode": null, "loyaltyPointsRedeemed": 0}	2026-11-10 09:51:36.056
cmwaig7vw003d01pghnjhd5c2	cmwaig5mp002v01pgxqnw6q8w	cmwaig5mn002u01pg6zf6i1ej	pos.sale_completed	Order	cmwaig7kk003701pgotdqyzm5	{"total": "7.5", "number": 1, "shiftId": "cmwaig6s6003501pg2kjm0pus", "giftCardId": null, "changeGiven": "0", "cashReceived": "7.5", "cashPaymentId": "cmwaig7vp003c01pgk4y8yjlq", "giftCardRedeemed": "0", "loyaltyPointsEarned": 0, "loyaltyPointsRedeemed": 0}	2026-11-10 09:51:36.428
cmwaig9yo003o01pglkxf8rvg	cmwaig8oo003f01pgv0mtrwwl	cmwaig8om003e01pguo7m647g	product.created	Product	cmwaig9yl003k01pgfsmnleon	{"sku": "E2E-1794304296645-RETAIL-DESKTOP", "storeId": "cmwaig8oq003h01pg52w7kv7t", "initialStock": 3}	2026-11-10 09:51:39.12
cmwaiga85003q01pge0hzspbb	cmwaig8oo003f01pgv0mtrwwl	cmwaig8om003e01pguo7m647g	promotion.created	Promotion	cmwaiga81003p01pg7j6qp8kt	{"code": "E2E1794304296645RETAILDESKTOP", "type": "PERCENTAGE", "value": "10", "endsOn": null, "startsOn": null, "productIds": [], "maxRedemptions": null, "minimumSubtotal": "0"}	2026-11-10 09:51:39.461
cmwaigafa003t01pgnlpe5413	cmwaig8oo003f01pgv0mtrwwl	cmwaig8om003e01pguo7m647g	gift_card.issued	GiftCard	cmwaigaf7003r01pgia9bhjir	{"lastFour": "B695", "expiresAt": null, "initialBalance": "5"}	2026-11-10 09:51:39.718
cmwaigal0003v01pgtb8j0oo1	cmwaig8oo003f01pgv0mtrwwl	cmwaig8om003e01pguo7m647g	register_shift.opened	RegisterShift	cmwaigal0003u01pg7405ccd0	{"note": null, "storeId": "cmwaig8oq003h01pg52w7kv7t", "openingCash": "0"}	2026-11-10 09:51:39.924
cmwaigawm003z01pg75x1pcy7	cmwaig8oo003f01pgv0mtrwwl	cmwaig8om003e01pguo7m647g	pos.draft_created	Order	cmwaigawh003w01pgbw8cfjs5	{"total": "180.00", "number": 1, "lineCount": 1, "promotionCode": "E2E1794304296645RETAILDESKTOP", "loyaltyPointsRedeemed": 0}	2026-11-10 09:51:40.342
cmwaigb0b004401pgf40r2vh5	cmwaig8oo003f01pgv0mtrwwl	cmwaig8om003e01pguo7m647g	pos.sale_completed	Order	cmwaigawh003w01pgbw8cfjs5	{"total": "180", "number": 1, "shiftId": "cmwaigal0003u01pg7405ccd0", "giftCardId": "cmwaigaf7003r01pgia9bhjir", "changeGiven": "0", "cashReceived": "175", "cashPaymentId": "cmwaigb09004301pg90ld1doo", "giftCardRedeemed": "5", "loyaltyPointsEarned": 0, "loyaltyPointsRedeemed": 0}	2026-11-10 09:51:40.475
cmwaigbah004701pg2t0wijbd	cmwaig8oo003f01pgv0mtrwwl	cmwaig8om003e01pguo7m647g	pos.refund_issued	Order	cmwaigawh003w01pgbw8cfjs5	{"amount": "10", "number": 1, "reason": "E2E partial refund", "shiftId": "cmwaigal0003u01pg7405ccd0", "cashRefundAmount": "9.73", "giftCardRefundAmount": "0.27"}	2026-11-10 09:51:40.841
cmwaigbhj004d01pg7sig2tnx	cmwaig8oo003f01pgv0mtrwwl	cmwaig8om003e01pguo7m647g	pos.sale_return_processed	SaleReturn	cmwaigbhd004a01pgeltgpzx8	{"items": [{"itemId": "cmwaigawi003x01pg5eymhwok", "quantity": 1, "refunded": "90.00", "restocked": true}], "reason": "E2E returned item", "orderId": "cmwaigawh003w01pgbw8cfjs5", "orderNumber": 1, "refundAmount": "90", "cashRefundAmount": "87.5", "giftCardRefundAmount": "2.5"}	2026-11-10 09:51:41.095
cmwaigd42004l01pgh0dalrkd	cmwaigc75004f01pg3es7l5jl	cmwaigc75004e01pgbcnzn5hg	supplier.created	Supplier	cmwaigd40004k01pge8386o0w	\N	2026-11-10 09:51:43.202
cmwaigdfa004q01pgmtuyxqi0	cmwaigc75004f01pg3es7l5jl	cmwaigc75004e01pgbcnzn5hg	product.created	Product	cmwaigdf2004m01pgcflv4qun	{"sku": "E2E-1794304301483-BUY-DESKTOP", "storeId": "cmwaigc77004h01pg05lcbt7g", "initialStock": 5}	2026-11-10 09:51:43.606
cmwaigdyt004t01pgc285jqna	cmwaigc75004f01pg3es7l5jl	cmwaigc75004e01pgbcnzn5hg	purchase_order.created	PurchaseOrder	cmwaigdyn004r01pgbhl9apeb	{"number": 1, "subtotal": "160", "lineCount": 1, "supplierId": "cmwaigd40004k01pge8386o0w"}	2026-11-10 09:51:44.309
cmwaigea9004w01pga7j6mb0z	cmwaigc75004f01pg3es7l5jl	cmwaigc75004e01pgbcnzn5hg	purchase_order.received	PurchaseOrder	cmwaigdyn004r01pgbhl9apeb	{"number": 1, "receivedLines": 1}	2026-11-10 09:51:44.721
cmwaigehs004y01pgmlu74unw	cmwaigc75004f01pg3es7l5jl	cmwaigc75004e01pgbcnzn5hg	supplier_invoice.recorded	SupplierInvoice	cmwaigehp004x01pg1h7e9wqa	{"note": null, "amount": "160", "dueDate": null, "supplierId": "cmwaigd40004k01pge8386o0w", "invoiceDate": "2026-11-10T00:00:00.000Z", "invoiceNumber": "INV-1794304301483-BUY-DESKTOP", "purchaseOrderId": "cmwaigdyn004r01pgbhl9apeb", "purchaseOrderNumber": 1}	2026-11-10 09:51:44.992
cmwaigf5h005501pgot19uhpo	cmwaigc75004f01pg3es7l5jl	cmwaigc75004e01pgbcnzn5hg	purchase_order.created	PurchaseOrder	cmwaigf5d005301pga6soj3r2	{"number": 2, "subtotal": "0", "lineCount": 1, "supplierId": "cmwaigd40004k01pge8386o0w"}	2026-11-10 09:51:45.845
cmwaigeq1005201pglpq9v4lz	cmwaigc75004f01pg3es7l5jl	cmwaigc75004e01pgbcnzn5hg	supplier_return.created	SupplierReturn	cmwaigepw004z01pgw9n0vigq	{"reason": "E2E damaged supplier stock", "quantity": 1, "unitCost": "8", "purchaseOrderId": "cmwaigdyn004r01pgbhl9apeb", "purchaseOrderItemId": "cmwaigdyq004s01pg6bn05zwb", "purchaseOrderNumber": 1}	2026-11-10 09:51:45.289
cmwaigfi7005801pgk59imdwn	cmwaigc75004f01pg3es7l5jl	cmwaigc75004e01pgbcnzn5hg	register_shift.opened	RegisterShift	cmwaigfi6005701pgmhcsk30v	{"note": null, "storeId": "cmwaigc77004h01pg05lcbt7g", "openingCash": "0"}	2026-11-10 09:51:46.303
cmwaigftl005c01pg45ueuhvo	cmwaigc75004f01pg3es7l5jl	cmwaigc75004e01pgbcnzn5hg	pos.draft_created	Order	cmwaigftb005901pgqhkjf15o	{"total": "25.00", "number": 1, "lineCount": 1, "promotionCode": null, "loyaltyPointsRedeemed": 0}	2026-11-10 09:51:46.713
cmwaigv6d006o01pg30jphs37	cmwaigtkk006d01pgpy03dx19	cmwaigtkj006c01pg58sv6ldj	register_shift.opened	RegisterShift	cmwaigv6b006n01pg42p5xsks	{"note": null, "storeId": "cmwaigtkl006f01pg8zzo0q04", "openingCash": "0"}	2026-11-10 09:52:06.613
cmwaigvrt006s01pgi9egx18z	cmwaigtkk006d01pgpy03dx19	cmwaigtkj006c01pg58sv6ldj	pos.draft_created	Order	cmwaigvre006p01pg6jr0x2f4	{"total": "7.50", "number": 1, "lineCount": 1, "promotionCode": null, "loyaltyPointsRedeemed": 0}	2026-11-10 09:52:07.385
cmwaigvxe006v01pg3o4lqjcq	cmwaigtkk006d01pgpy03dx19	cmwaigtkj006c01pg58sv6ldj	pos.sale_completed	Order	cmwaigvre006p01pg6jr0x2f4	{"total": "7.5", "number": 1, "shiftId": "cmwaigv6b006n01pg42p5xsks", "giftCardId": null, "changeGiven": "0", "cashReceived": "7.5", "cashPaymentId": "cmwaigvxc006u01pg6sz9nono", "giftCardRedeemed": "0", "loyaltyPointsEarned": 0, "loyaltyPointsRedeemed": 0}	2026-11-10 09:52:07.586
cmwaigyw6007h01pgo8dw8v4y	cmwaigwjq006x01pg31heybci	cmwaigwjp006w01pg975n2vhw	pos.draft_created	Order	cmwaigyw0007e01pggje0jfqt	{"total": "180.00", "number": 1, "lineCount": 1, "promotionCode": "E2E1794304327770RETAILMOBILE", "loyaltyPointsRedeemed": 0}	2026-11-10 09:52:11.43
cmwaih2pb008o01pg56kmogx9	cmwaih06g007x01pgtkf9eupe	cmwaih06f007w01pgeobpuo9b	purchase_order.cancelled	PurchaseOrder	cmwaih2i7008l01pgg8rsew98	{"number": 2}	2026-11-10 09:52:16.367
cmwaih32h008q01pg7h1amwoh	cmwaih06g007x01pgtkf9eupe	cmwaih06f007w01pgeobpuo9b	register_shift.opened	RegisterShift	cmwaih32b008p01pg39nth6wa	{"note": null, "storeId": "cmwaih06h007z01pgvrpcis48", "openingCash": "0"}	2026-11-10 09:52:16.841
cmwaih3pa008x01pg4no9eg6k	cmwaih06g007x01pgtkf9eupe	cmwaih06f007w01pgeobpuo9b	pos.sale_completed	Order	cmwaih3k7008r01pgsvhl4naw	{"total": "25", "number": 1, "shiftId": "cmwaih32b008p01pg39nth6wa", "giftCardId": null, "changeGiven": "0", "cashReceived": "25", "cashPaymentId": "cmwaih3p5008w01pg2jogbzn7", "giftCardRedeemed": "0", "loyaltyPointsEarned": 0, "loyaltyPointsRedeemed": 0}	2026-11-10 09:52:17.662
cmwaigfx2005f01pggcu95eeb	cmwaigc75004f01pg3es7l5jl	cmwaigc75004e01pgbcnzn5hg	pos.sale_completed	Order	cmwaigftb005901pgqhkjf15o	{"total": "25", "number": 1, "shiftId": "cmwaigfi6005701pgmhcsk30v", "giftCardId": null, "changeGiven": "0", "cashReceived": "25", "cashPaymentId": "cmwaigfx0005e01pgsk1tkufh", "giftCardRedeemed": "0", "loyaltyPointsEarned": 0, "loyaltyPointsRedeemed": 0}	2026-11-10 09:51:46.838
cmwaigse8006201pgn6r1vgmv	cmwaigr27005t01pgr1k4pu3r	cmwaigr26005s01pgashbo3u9	product.created	Product	cmwaigse0005y01pgeazz756t	{"sku": "E2E-1794304320709-POS-MOBILE", "storeId": "cmwaigr28005v01pg3asfcepf", "initialStock": 10}	2026-11-10 09:52:03.008
cmwaigsl2006401pg9stob4nj	cmwaigr27005t01pgr1k4pu3r	cmwaigr26005s01pgashbo3u9	register_shift.opened	RegisterShift	cmwaigsl0006301pgeieid8tw	{"note": null, "storeId": "cmwaigr28005v01pg3asfcepf", "openingCash": "0"}	2026-11-10 09:52:03.254
cmwaigsux006801pg1w18xl0z	cmwaigr27005t01pgr1k4pu3r	cmwaigr26005s01pgashbo3u9	pos.draft_created	Order	cmwaigsuq006501pg5s55sbfy	{"total": "25.00", "number": 1, "lineCount": 1, "promotionCode": null, "loyaltyPointsRedeemed": 0}	2026-11-10 09:52:03.609
cmwaigupw006m01pgxbky2ovh	cmwaigtkk006d01pgpy03dx19	cmwaigtkj006c01pg58sv6ldj	product.created	Product	cmwaigupp006i01pgp2mbdtv0	{"sku": "E2E-1794304324001-OFFLINE-MOBILE", "storeId": "cmwaigtkl006f01pg8zzo0q04", "initialStock": 5}	2026-11-10 09:52:06.02
cmwaigz1q007m01pgdxbkiq8h	cmwaigwjq006x01pg31heybci	cmwaigwjp006w01pg975n2vhw	pos.sale_completed	Order	cmwaigyw0007e01pggje0jfqt	{"total": "180", "number": 1, "shiftId": "cmwaigyl4007c01pgjn862ob7", "giftCardId": "cmwaigyc0007901pgap5gm4yi", "changeGiven": "0", "cashReceived": "175", "cashPaymentId": "cmwaigz1o007l01pg5igm2czl", "giftCardRedeemed": "5", "loyaltyPointsEarned": 0, "loyaltyPointsRedeemed": 0}	2026-11-10 09:52:11.63
cmwaigz9y007p01pgsaaon3en	cmwaigwjq006x01pg31heybci	cmwaigwjp006w01pg975n2vhw	pos.refund_issued	Order	cmwaigyw0007e01pggje0jfqt	{"amount": "10", "number": 1, "reason": "E2E partial refund", "shiftId": "cmwaigyl4007c01pgjn862ob7", "cashRefundAmount": "9.73", "giftCardRefundAmount": "0.27"}	2026-11-10 09:52:11.926
cmwaigzgx007v01pgql412981	cmwaigwjq006x01pg31heybci	cmwaigwjp006w01pg975n2vhw	pos.sale_return_processed	SaleReturn	cmwaigzgp007s01pg0t8eti00	{"items": [{"itemId": "cmwaigyw1007f01pgpyod2qbf", "quantity": 1, "refunded": "90.00", "restocked": true}], "reason": "E2E returned item", "orderId": "cmwaigyw0007e01pggje0jfqt", "orderNumber": 1, "refundAmount": "90", "cashRefundAmount": "87.5", "giftCardRefundAmount": "2.5"}	2026-11-10 09:52:12.177
cmwaih1bd008801pgqgydgeex	cmwaih06g007x01pgtkf9eupe	cmwaih06f007w01pgeobpuo9b	product.created	Product	cmwaih1b9008401pg9vndm5nk	{"sku": "E2E-1794304332563-BUY-MOBILE", "storeId": "cmwaih06h007z01pgvrpcis48", "initialStock": 5}	2026-11-10 09:52:14.569
cmwaih1l0008b01pgzkfge31l	cmwaih06g007x01pgtkf9eupe	cmwaih06f007w01pgeobpuo9b	purchase_order.created	PurchaseOrder	cmwaih1kz008901pg3hvkacy7	{"number": 1, "subtotal": "160", "lineCount": 1, "supplierId": "cmwaih13d008201pgm0xvmhnm"}	2026-11-10 09:52:14.916
cmwaih1xf008g01pgz1bwkypn	cmwaih06g007x01pgtkf9eupe	cmwaih06f007w01pgeobpuo9b	supplier_invoice.recorded	SupplierInvoice	cmwaih1xe008f01pgphdeqls7	{"note": null, "amount": "160", "dueDate": null, "supplierId": "cmwaih13d008201pgm0xvmhnm", "invoiceDate": "2026-11-10T00:00:00.000Z", "invoiceNumber": "INV-1794304332563-BUY-MOBILE", "purchaseOrderId": "cmwaih1kz008901pg3hvkacy7", "purchaseOrderNumber": 1}	2026-11-10 09:52:15.363
cmwaih231008k01pg144jlt60	cmwaih06g007x01pgtkf9eupe	cmwaih06f007w01pgeobpuo9b	supplier_return.created	SupplierReturn	cmwaih22y008h01pgylsadvti	{"reason": "E2E damaged supplier stock", "quantity": 1, "unitCost": "8", "purchaseOrderId": "cmwaih1kz008901pg3hvkacy7", "purchaseOrderItemId": "cmwaih1kz008a01pg3v0opnld", "purchaseOrderNumber": 1}	2026-11-10 09:52:15.565
cmwaigszj006b01pgyrqnmrry	cmwaigr27005t01pgr1k4pu3r	cmwaigr26005s01pgashbo3u9	pos.sale_completed	Order	cmwaigsuq006501pg5s55sbfy	{"total": "25", "number": 1, "shiftId": "cmwaigsl0006301pgeieid8tw", "giftCardId": null, "changeGiven": "0", "cashReceived": "25", "cashPaymentId": "cmwaigszh006a01pgy27h8ksv", "giftCardRedeemed": "0", "loyaltyPointsEarned": 0, "loyaltyPointsRedeemed": 0}	2026-11-10 09:52:03.775
cmwaigxvf007601pgp8yxh905	cmwaigwjq006x01pg31heybci	cmwaigwjp006w01pg975n2vhw	product.created	Product	cmwaigxv8007201pgpqw4vy2b	{"sku": "E2E-1794304327770-RETAIL-MOBILE", "storeId": "cmwaigwjs006z01pghpv4rhtr", "initialStock": 3}	2026-11-10 09:52:10.107
cmwaigy4f007801pgwxrk7gt0	cmwaigwjq006x01pg31heybci	cmwaigwjp006w01pg975n2vhw	promotion.created	Promotion	cmwaigy4c007701pg19s5f4e6	{"code": "E2E1794304327770RETAILMOBILE", "type": "PERCENTAGE", "value": "10", "endsOn": null, "startsOn": null, "productIds": [], "maxRedemptions": null, "minimumSubtotal": "0"}	2026-11-10 09:52:10.431
cmwaih13g008301pgl6kdqk39	cmwaih06g007x01pgtkf9eupe	cmwaih06f007w01pgeobpuo9b	supplier.created	Supplier	cmwaih13d008201pgm0xvmhnm	\N	2026-11-10 09:52:14.284
cmwaigyc6007b01pgs7q7hbi2	cmwaigwjq006x01pg31heybci	cmwaigwjp006w01pg975n2vhw	gift_card.issued	GiftCard	cmwaigyc0007901pgap5gm4yi	{"lastFour": "F7F4", "expiresAt": null, "initialBalance": "5"}	2026-11-10 09:52:10.71
cmwaigyl5007d01pg1a7zoqv9	cmwaigwjq006x01pg31heybci	cmwaigwjp006w01pg975n2vhw	register_shift.opened	RegisterShift	cmwaigyl4007c01pgjn862ob7	{"note": null, "storeId": "cmwaigwjs006z01pghpv4rhtr", "openingCash": "0"}	2026-11-10 09:52:11.033
cmwaih2ib008n01pgj8go9ggh	cmwaih06g007x01pgtkf9eupe	cmwaih06f007w01pgeobpuo9b	purchase_order.created	PurchaseOrder	cmwaih2i7008l01pgg8rsew98	{"number": 2, "subtotal": "0", "lineCount": 1, "supplierId": "cmwaih13d008201pgm0xvmhnm"}	2026-11-10 09:52:16.115
cmwaih3ke008u01pg36mcrydt	cmwaih06g007x01pgtkf9eupe	cmwaih06f007w01pgeobpuo9b	pos.draft_created	Order	cmwaih3k7008r01pgsvhl4naw	{"total": "25.00", "number": 1, "lineCount": 1, "promotionCode": null, "loyaltyPointsRedeemed": 0}	2026-11-10 09:52:17.486
cmwaih1qo008e01pgqw7854wd	cmwaih06g007x01pgtkf9eupe	cmwaih06f007w01pgeobpuo9b	purchase_order.received	PurchaseOrder	cmwaih1kz008901pg3hvkacy7	{"number": 1, "receivedLines": 1}	2026-11-10 09:52:15.12
cmwaii9iv009i01pg4osetsbm	cmwaii8rt009b01pgpl4t7vwz	cmwaii8rs009a01pg738okhyp	organization.invitation_accepted	OrganizationMembership	cmwaii9ir009h01pgsb4l40w2	{"role": "CASHIER", "email": "e2e-employee-invite-desktop-1794304383668@example.com", "storeIds": ["cmwaii8rv009d01pg1j3r4mib"], "registerIds": []}	2026-11-10 09:53:11.863
cmwaiio2700am01pgw3a9351z	cmwaiimqw00ad01pg1n6dlk9s	cmwaiimqv00ac01pgyget1wg9	product.created	Product	cmwaiio2000ai01pgrilirtkm	{"sku": "E2E-1794304408459-POS-DESKTOP", "storeId": "cmwaiimqy00af01pg7i56f32l", "initialStock": 10}	2026-11-10 09:53:30.703
cmwaiio8o00ao01pgskata0o2	cmwaiimqw00ad01pg1n6dlk9s	cmwaiimqv00ac01pgyget1wg9	register_shift.opened	RegisterShift	cmwaiio8n00an01pgkjcbjpji	{"note": null, "storeId": "cmwaiimqy00af01pg7i56f32l", "openingCash": "0"}	2026-11-10 09:53:30.936
cmwaiiojq00as01pgjxiq0qn1	cmwaiimqw00ad01pg1n6dlk9s	cmwaiimqv00ac01pgyget1wg9	pos.draft_created	Order	cmwaiioji00ap01pg2q6nr17i	{"total": "25.00", "number": 1, "lineCount": 1, "promotionCode": null, "loyaltyPointsRedeemed": 0}	2026-11-10 09:53:31.334
cmwaiiony00av01pgzv2bdq1z	cmwaiimqw00ad01pg1n6dlk9s	cmwaiimqv00ac01pgyget1wg9	pos.sale_completed	Order	cmwaiioji00ap01pg2q6nr17i	{"total": "25", "number": 1, "shiftId": "cmwaiio8n00an01pgkjcbjpji", "giftCardId": null, "changeGiven": "0", "cashReceived": "25", "cashPaymentId": "cmwaiionw00au01pgw1xcd45m", "giftCardRedeemed": "0", "loyaltyPointsEarned": 0, "loyaltyPointsRedeemed": 0}	2026-11-10 09:53:31.486
cmwaiiqlh00b601pgyp3gauhr	cmwaiip9r00ax01pg9jg9qxop	cmwaiip9q00aw01pghcj9zt31	product.created	Product	cmwaiiql900b201pgbfcurjak	{"sku": "E2E-1794304411732-OFFLINE-DESKTOP", "storeId": "cmwaiip9t00az01pgd2aa0u01", "initialStock": 5}	2026-11-10 09:53:33.989
cmwaiiqs400b801pg6dxd5n52	cmwaiip9r00ax01pg9jg9qxop	cmwaiip9q00aw01pghcj9zt31	register_shift.opened	RegisterShift	cmwaiiqs300b701pgpdwqiopt	{"note": null, "storeId": "cmwaiip9t00az01pgd2aa0u01", "openingCash": "0"}	2026-11-10 09:53:34.228
cmwaiir6v00bc01pgevporo2q	cmwaiip9r00ax01pg9jg9qxop	cmwaiip9q00aw01pghcj9zt31	pos.draft_created	Order	cmwaiir6m00b901pgmbs2wqxz	{"total": "7.50", "number": 1, "lineCount": 1, "promotionCode": null, "loyaltyPointsRedeemed": 0}	2026-11-10 09:53:34.759
cmwaiirc700bf01pginqfamki	cmwaiip9r00ax01pg9jg9qxop	cmwaiip9q00aw01pghcj9zt31	pos.sale_completed	Order	cmwaiir6m00b901pgmbs2wqxz	{"total": "7.5", "number": 1, "shiftId": "cmwaiiqs300b701pgpdwqiopt", "giftCardId": null, "changeGiven": "0", "cashReceived": "7.5", "cashPaymentId": "cmwaiirc300be01pgxasnbgq9", "giftCardRedeemed": "0", "loyaltyPointsEarned": 0, "loyaltyPointsRedeemed": 0}	2026-11-10 09:53:34.951
cmwaiitkl00bq01pgykz3l3zw	cmwaiisg700bh01pgby6qtij5	cmwaiisg500bg01pgi1qtrtwt	product.created	Product	cmwaiitkg00bm01pgesfuv0lz	{"sku": "E2E-1794304415087-RETAIL-DESKTOP", "storeId": "cmwaiisg900bj01pg1d4045iw", "initialStock": 3}	2026-11-10 09:53:37.845
cmwaiitut00bs01pgttdit55l	cmwaiisg700bh01pgby6qtij5	cmwaiisg500bg01pgi1qtrtwt	promotion.created	Promotion	cmwaiituq00br01pgyrviwb0y	{"code": "E2E1794304415087RETAILDESKTOP", "type": "PERCENTAGE", "value": "10", "endsOn": null, "startsOn": null, "productIds": [], "maxRedemptions": null, "minimumSubtotal": "0"}	2026-11-10 09:53:38.213
cmwaiiu3600bv01pgtbaks5fv	cmwaiisg700bh01pgby6qtij5	cmwaiisg500bg01pgi1qtrtwt	gift_card.issued	GiftCard	cmwaiiu3200bt01pg1rannw8d	{"lastFour": "2A6E", "expiresAt": null, "initialBalance": "5"}	2026-11-10 09:53:38.514
cmwaiiubu00bx01pgs64gjz5x	cmwaiisg700bh01pgby6qtij5	cmwaiisg500bg01pgi1qtrtwt	register_shift.opened	RegisterShift	cmwaiiubt00bw01pgol29bbd7	{"note": null, "storeId": "cmwaiisg900bj01pg1d4045iw", "openingCash": "0"}	2026-11-10 09:53:38.826
cmwaiiume00c101pghdltde90	cmwaiisg700bh01pgby6qtij5	cmwaiisg500bg01pgi1qtrtwt	pos.draft_created	Order	cmwaiiuma00by01pgdgc8r126	{"total": "180.00", "number": 1, "lineCount": 1, "promotionCode": "E2E1794304415087RETAILDESKTOP", "loyaltyPointsRedeemed": 0}	2026-11-10 09:53:39.206
cmwaiiuqj00c601pgieppqhs5	cmwaiisg700bh01pgby6qtij5	cmwaiisg500bg01pgi1qtrtwt	pos.sale_completed	Order	cmwaiiuma00by01pgdgc8r126	{"total": "180", "number": 1, "shiftId": "cmwaiiubt00bw01pgol29bbd7", "giftCardId": "cmwaiiu3200bt01pg1rannw8d", "changeGiven": "0", "cashReceived": "175", "cashPaymentId": "cmwaiiuqh00c501pg2danr30l", "giftCardRedeemed": "5", "loyaltyPointsEarned": 0, "loyaltyPointsRedeemed": 0}	2026-11-10 09:53:39.355
cmwaiiuyt00c901pg0pjt522p	cmwaiisg700bh01pgby6qtij5	cmwaiisg500bg01pgi1qtrtwt	pos.refund_issued	Order	cmwaiiuma00by01pgdgc8r126	{"amount": "10", "number": 1, "reason": "E2E partial refund", "shiftId": "cmwaiiubt00bw01pgol29bbd7", "cashRefundAmount": "9.73", "giftCardRefundAmount": "0.27"}	2026-11-10 09:53:39.653
cmwaiiv6u00cf01pggdjyny5q	cmwaiisg700bh01pgby6qtij5	cmwaiisg500bg01pgi1qtrtwt	pos.sale_return_processed	SaleReturn	cmwaiiv6o00cc01pg9eh9kiys	{"items": [{"itemId": "cmwaiiuma00bz01pg24k2q3nv", "quantity": 1, "refunded": "90.00", "restocked": true}], "reason": "E2E returned item", "orderId": "cmwaiiuma00by01pgdgc8r126", "orderNumber": 1, "refundAmount": "90", "cashRefundAmount": "87.5", "giftCardRefundAmount": "2.5"}	2026-11-10 09:53:39.942
cmwaiiwqt00cn01pg8912kiwm	cmwaiivw800ch01pg4pk3hhtp	cmwaiivw700cg01pgsiq6fmws	supplier.created	Supplier	cmwaiiwqs00cm01pgyas5stce	\N	2026-11-10 09:53:41.957
cmwaiiwz600cs01pg4k5e8c1v	cmwaiivw800ch01pg4pk3hhtp	cmwaiivw700cg01pgsiq6fmws	product.created	Product	cmwaiiwz300co01pglqclnk0a	{"sku": "E2E-1794304420307-BUY-DESKTOP", "storeId": "cmwaiivwb00cj01pghjc96170", "initialStock": 5}	2026-11-10 09:53:42.258
cmwaiix9300cv01pg3tmrp6vl	cmwaiivw800ch01pg4pk3hhtp	cmwaiivw700cg01pgsiq6fmws	purchase_order.created	PurchaseOrder	cmwaiix9100ct01pgz5iyxfal	{"number": 1, "subtotal": "160", "lineCount": 1, "supplierId": "cmwaiiwqs00cm01pgyas5stce"}	2026-11-10 09:53:42.615
cmwaiixel00cy01pg8k84p4dd	cmwaiivw800ch01pg4pk3hhtp	cmwaiivw700cg01pgsiq6fmws	purchase_order.received	PurchaseOrder	cmwaiix9100ct01pgz5iyxfal	{"number": 1, "receivedLines": 1}	2026-11-10 09:53:42.813
cmwaiixnl00d001pgntdf5ar6	cmwaiivw800ch01pg4pk3hhtp	cmwaiivw700cg01pgsiq6fmws	supplier_invoice.recorded	SupplierInvoice	cmwaiixnj00cz01pgp91b46i3	{"note": null, "amount": "160", "dueDate": null, "supplierId": "cmwaiiwqs00cm01pgyas5stce", "invoiceDate": "2026-11-10T00:00:00.000Z", "invoiceNumber": "INV-1794304420307-BUY-DESKTOP", "purchaseOrderId": "cmwaiix9100ct01pgz5iyxfal", "purchaseOrderNumber": 1}	2026-11-10 09:53:43.137
cmwaiixt700d401pg96hvcoyl	cmwaiivw800ch01pg4pk3hhtp	cmwaiivw700cg01pgsiq6fmws	supplier_return.created	SupplierReturn	cmwaiixt300d101pgrx13pysn	{"reason": "E2E damaged supplier stock", "quantity": 1, "unitCost": "8", "purchaseOrderId": "cmwaiix9100ct01pgz5iyxfal", "purchaseOrderItemId": "cmwaiix9200cu01pg2mdebxu4", "purchaseOrderNumber": 1}	2026-11-10 09:53:43.339
cmwaiiy3h00d701pgmrig7vj9	cmwaiivw800ch01pg4pk3hhtp	cmwaiivw700cg01pgsiq6fmws	purchase_order.created	PurchaseOrder	cmwaiiy3f00d501pgwyycpzb7	{"number": 2, "subtotal": "0", "lineCount": 1, "supplierId": "cmwaiiwqs00cm01pgyas5stce"}	2026-11-10 09:53:43.709
cmwaiiy7n00d801pgn503vztp	cmwaiivw800ch01pg4pk3hhtp	cmwaiivw700cg01pgsiq6fmws	purchase_order.cancelled	PurchaseOrder	cmwaiiy3f00d501pgwyycpzb7	{"number": 2}	2026-11-10 09:53:43.859
cmwaiiyf300da01pg8qmo5nli	cmwaiivw800ch01pg4pk3hhtp	cmwaiivw700cg01pgsiq6fmws	register_shift.opened	RegisterShift	cmwaiiyf100d901pguac3ef01	{"note": null, "storeId": "cmwaiivwb00cj01pghjc96170", "openingCash": "0"}	2026-11-10 09:53:44.127
cmwaiiypk00de01pgnzmmpoxp	cmwaiivw800ch01pg4pk3hhtp	cmwaiivw700cg01pgsiq6fmws	pos.draft_created	Order	cmwaiiypd00db01pgm7gwrnma	{"total": "25.00", "number": 1, "lineCount": 1, "promotionCode": null, "loyaltyPointsRedeemed": 0}	2026-11-10 09:53:44.504
cmwaiiys600dh01pggbnity7a	cmwaiivw800ch01pg4pk3hhtp	cmwaiivw700cg01pgsiq6fmws	pos.sale_completed	Order	cmwaiiypd00db01pgm7gwrnma	{"total": "25", "number": 1, "shiftId": "cmwaiiyf100d901pguac3ef01", "giftCardId": null, "changeGiven": "0", "cashReceived": "25", "cashPaymentId": "cmwaiiys400dg01pgeppz03dw", "giftCardRedeemed": "0", "loyaltyPointsEarned": 0, "loyaltyPointsRedeemed": 0}	2026-11-10 09:53:44.598
cmwaij9bd00e201pg5onk45y5	cmwaij8kt00dv01pgmg2o0b2x	cmwaij8ks00du01pgrokqjgq9	organization.invitation_accepted	OrganizationMembership	cmwaij9bb00e101pgdfrb2z7n	{"role": "CASHIER", "email": "e2e-employee-invite-mobile-1794304431145@example.com", "storeIds": ["cmwaij8kv00dx01pgwx4dkp6v"], "registerIds": []}	2026-11-10 09:53:58.249
cmwaijh4800ej01pg1et8c1eb	cmwaijg7600ea01pgxa6gtkxz	cmwaijg7600e901pglm79xjh3	product.created	Product	cmwaijh4400ef01pg029cas8i	{"sku": "E2E-1794304446574-POS-MOBILE", "storeId": "cmwaijg7800ec01pg19qomv9z", "initialStock": 10}	2026-11-10 09:54:08.36
cmwaijhb400el01pgwp4plolw	cmwaijg7600ea01pgxa6gtkxz	cmwaijg7600e901pglm79xjh3	register_shift.opened	RegisterShift	cmwaijhb300ek01pgmskf9bbr	{"note": null, "storeId": "cmwaijg7800ec01pg19qomv9z", "openingCash": "0"}	2026-11-10 09:54:08.608
cmwaijhl400ep01pgye1iwqck	cmwaijg7600ea01pgxa6gtkxz	cmwaijg7600e901pglm79xjh3	pos.draft_created	Order	cmwaijhky00em01pgvbw1qr7r	{"total": "25.00", "number": 1, "lineCount": 1, "promotionCode": null, "loyaltyPointsRedeemed": 0}	2026-11-10 09:54:08.968
cmwaijhpu00es01pg094p1zg3	cmwaijg7600ea01pgxa6gtkxz	cmwaijg7600e901pglm79xjh3	pos.sale_completed	Order	cmwaijhky00em01pgvbw1qr7r	{"total": "25", "number": 1, "shiftId": "cmwaijhb300ek01pgmskf9bbr", "giftCardId": null, "changeGiven": "0", "cashReceived": "25", "cashPaymentId": "cmwaijhps00er01pg0yizsujy", "giftCardRedeemed": "0", "loyaltyPointsEarned": 0, "loyaltyPointsRedeemed": 0}	2026-11-10 09:54:09.138
cmwaijjz900f301pgfafor955	cmwaijiqo00eu01pg5eqghgte	cmwaijiqi00et01pggdygfbi5	product.created	Product	cmwaijjz400ez01pg8giycpco	{"sku": "E2E-1794304449373-OFFLINE-MOBILE", "storeId": "cmwaijiqx00ew01pgkbovfnh7", "initialStock": 5}	2026-11-10 09:54:12.069
cmwaijk7w00f501pglodd99a3	cmwaijiqo00eu01pg5eqghgte	cmwaijiqi00et01pggdygfbi5	register_shift.opened	RegisterShift	cmwaijk7u00f401pgyu4rqb3c	{"note": null, "storeId": "cmwaijiqx00ew01pgkbovfnh7", "openingCash": "0"}	2026-11-10 09:54:12.38
cmwaijkmx00f901pgcqmmtyz8	cmwaijiqo00eu01pg5eqghgte	cmwaijiqi00et01pggdygfbi5	pos.draft_created	Order	cmwaijkmq00f601pgnt8sxacc	{"total": "7.50", "number": 1, "lineCount": 1, "promotionCode": null, "loyaltyPointsRedeemed": 0}	2026-11-10 09:54:12.921
cmwaijkpy00fc01pg4j2vnlj2	cmwaijiqo00eu01pg5eqghgte	cmwaijiqi00et01pggdygfbi5	pos.sale_completed	Order	cmwaijkmq00f601pgnt8sxacc	{"total": "7.5", "number": 1, "shiftId": "cmwaijk7u00f401pgyu4rqb3c", "giftCardId": null, "changeGiven": "0", "cashReceived": "7.5", "cashPaymentId": "cmwaijkpw00fb01pgv2z9joj0", "giftCardRedeemed": "0", "loyaltyPointsEarned": 0, "loyaltyPointsRedeemed": 0}	2026-11-10 09:54:13.03
cmwaijmj200fn01pg3wb0mtvn	cmwaijl6v00fe01pgzb587ypk	cmwaijl6u00fd01pg1p105tfj	product.created	Product	cmwaijmiv00fj01pgl9ufrd3u	{"sku": "E2E-1794304453120-RETAIL-MOBILE", "storeId": "cmwaijl6w00fg01pgvmns9z98", "initialStock": 3}	2026-11-10 09:54:15.374
cmwaijmve00fp01pgi3y04nso	cmwaijl6v00fe01pgzb587ypk	cmwaijl6u00fd01pg1p105tfj	promotion.created	Promotion	cmwaijmvc00fo01pgh0545fyw	{"code": "E2E1794304453120RETAILMOBILE", "type": "PERCENTAGE", "value": "10", "endsOn": null, "startsOn": null, "productIds": [], "maxRedemptions": null, "minimumSubtotal": "0"}	2026-11-10 09:54:15.818
cmwaijn5p00fs01pgtgyy1xnv	cmwaijl6v00fe01pgzb587ypk	cmwaijl6u00fd01pg1p105tfj	gift_card.issued	GiftCard	cmwaijn5k00fq01pggbdv2cff	{"lastFour": "7635", "expiresAt": null, "initialBalance": "5"}	2026-11-10 09:54:16.189
cmwaijnf900fu01pgylcgt13j	cmwaijl6v00fe01pgzb587ypk	cmwaijl6u00fd01pg1p105tfj	register_shift.opened	RegisterShift	cmwaijnf700ft01pg0jawe6nu	{"note": null, "storeId": "cmwaijl6w00fg01pgvmns9z98", "openingCash": "0"}	2026-11-10 09:54:16.533
cmwaijnry00fy01pgeqbniqi5	cmwaijl6v00fe01pgzb587ypk	cmwaijl6u00fd01pg1p105tfj	pos.draft_created	Order	cmwaijnrr00fv01pgah32ivs1	{"total": "180.00", "number": 1, "lineCount": 1, "promotionCode": "E2E1794304453120RETAILMOBILE", "loyaltyPointsRedeemed": 0}	2026-11-10 09:54:16.99
cmwaijnvc00g301pgqcibk7e2	cmwaijl6v00fe01pgzb587ypk	cmwaijl6u00fd01pg1p105tfj	pos.sale_completed	Order	cmwaijnrr00fv01pgah32ivs1	{"total": "180", "number": 1, "shiftId": "cmwaijnf700ft01pg0jawe6nu", "giftCardId": "cmwaijn5k00fq01pggbdv2cff", "changeGiven": "0", "cashReceived": "175", "cashPaymentId": "cmwaijnva00g201pgfw2eui6g", "giftCardRedeemed": "5", "loyaltyPointsEarned": 0, "loyaltyPointsRedeemed": 0}	2026-11-10 09:54:17.112
cmwaijo3d00g601pgivlc0gm9	cmwaijl6v00fe01pgzb587ypk	cmwaijl6u00fd01pg1p105tfj	pos.refund_issued	Order	cmwaijnrr00fv01pgah32ivs1	{"amount": "10", "number": 1, "reason": "E2E partial refund", "shiftId": "cmwaijnf700ft01pg0jawe6nu", "cashRefundAmount": "9.73", "giftCardRefundAmount": "0.27"}	2026-11-10 09:54:17.401
cmwaijo9i00gc01pgu97o6kmy	cmwaijl6v00fe01pgzb587ypk	cmwaijl6u00fd01pg1p105tfj	pos.sale_return_processed	SaleReturn	cmwaijo9d00g901pg8nxskaqd	{"items": [{"itemId": "cmwaijnrs00fw01pgog061bfr", "quantity": 1, "refunded": "90.00", "restocked": true}], "reason": "E2E returned item", "orderId": "cmwaijnrr00fv01pgah32ivs1", "orderNumber": 1, "refundAmount": "90", "cashRefundAmount": "87.5", "giftCardRefundAmount": "2.5"}	2026-11-10 09:54:17.622
cmwaijpwa00gk01pg6lbuhd4y	cmwaijozf00ge01pgp6xsvv6u	cmwaijoze00gd01pgl3zl1j13	supplier.created	Supplier	cmwaijpw900gj01pg90vtiu8k	\N	2026-11-10 09:54:19.738
cmwaijq4s00gp01pg88h6pzy3	cmwaijozf00ge01pgp6xsvv6u	cmwaijoze00gd01pgl3zl1j13	product.created	Product	cmwaijq4o00gl01pgcwuaa2l1	{"sku": "E2E-1794304458022-BUY-MOBILE", "storeId": "cmwaijozh00gg01pg5vz62wuy", "initialStock": 5}	2026-11-10 09:54:20.044
cmwaijqdy00gs01pg17sezuxl	cmwaijozf00ge01pgp6xsvv6u	cmwaijoze00gd01pgl3zl1j13	purchase_order.created	PurchaseOrder	cmwaijqdv00gq01pglav38ny5	{"number": 1, "subtotal": "160", "lineCount": 1, "supplierId": "cmwaijpw900gj01pg90vtiu8k"}	2026-11-10 09:54:20.374
cmwaijqir00gv01pgg5mpeawf	cmwaijozf00ge01pgp6xsvv6u	cmwaijoze00gd01pgl3zl1j13	purchase_order.received	PurchaseOrder	cmwaijqdv00gq01pglav38ny5	{"number": 1, "receivedLines": 1}	2026-11-10 09:54:20.547
cmwaijqp200gx01pgcnd4vhyn	cmwaijozf00ge01pgp6xsvv6u	cmwaijoze00gd01pgl3zl1j13	supplier_invoice.recorded	SupplierInvoice	cmwaijqp100gw01pgpzp7ff75	{"note": null, "amount": "160", "dueDate": null, "supplierId": "cmwaijpw900gj01pg90vtiu8k", "invoiceDate": "2026-11-10T00:00:00.000Z", "invoiceNumber": "INV-1794304458022-BUY-MOBILE", "purchaseOrderId": "cmwaijqdv00gq01pglav38ny5", "purchaseOrderNumber": 1}	2026-11-10 09:54:20.774
cmwaijr9000h501pgbbza1i7z	cmwaijozf00ge01pgp6xsvv6u	cmwaijoze00gd01pgl3zl1j13	purchase_order.cancelled	PurchaseOrder	cmwaijr4b00h201pgh2rmc78i	{"number": 2}	2026-11-10 09:54:21.492
cmwaijquf00h101pg7ga80lqs	cmwaijozf00ge01pgp6xsvv6u	cmwaijoze00gd01pgl3zl1j13	supplier_return.created	SupplierReturn	cmwaijqub00gy01pgb4dxm5cu	{"reason": "E2E damaged supplier stock", "quantity": 1, "unitCost": "8", "purchaseOrderId": "cmwaijqdv00gq01pglav38ny5", "purchaseOrderItemId": "cmwaijqdw00gr01pgcsbfjyeq", "purchaseOrderNumber": 1}	2026-11-10 09:54:20.967
cmwaijr4d00h401pgpv218lhe	cmwaijozf00ge01pgp6xsvv6u	cmwaijoze00gd01pgl3zl1j13	purchase_order.created	PurchaseOrder	cmwaijr4b00h201pgh2rmc78i	{"number": 2, "subtotal": "0", "lineCount": 1, "supplierId": "cmwaijpw900gj01pg90vtiu8k"}	2026-11-10 09:54:21.325
cmwaijrgh00h701pg25ciwhar	cmwaijozf00ge01pgp6xsvv6u	cmwaijoze00gd01pgl3zl1j13	register_shift.opened	RegisterShift	cmwaijrgf00h601pgpfuxl5uz	{"note": null, "storeId": "cmwaijozh00gg01pg5vz62wuy", "openingCash": "0"}	2026-11-10 09:54:21.761
cmwaijrta00he01pg2zeool2r	cmwaijozf00ge01pgp6xsvv6u	cmwaijoze00gd01pgl3zl1j13	pos.sale_completed	Order	cmwaijrp900h801pgzu47dq0t	{"total": "25", "number": 1, "shiftId": "cmwaijrgf00h601pgpfuxl5uz", "giftCardId": null, "changeGiven": "0", "cashReceived": "25", "cashPaymentId": "cmwaijrt800hd01pg4lh7z4l6", "giftCardRedeemed": "0", "loyaltyPointsEarned": 0, "loyaltyPointsRedeemed": 0}	2026-11-10 09:54:22.222
cmwaijrpe00hb01pgetgn6gn8	cmwaijozf00ge01pgp6xsvv6u	cmwaijoze00gd01pgl3zl1j13	pos.draft_created	Order	cmwaijrp900h801pgzu47dq0t	{"total": "25.00", "number": 1, "lineCount": 1, "promotionCode": null, "loyaltyPointsRedeemed": 0}	2026-11-10 09:54:22.082
\.


--
-- TOC entry 4270 (class 0 OID 25746)
-- Dependencies: 261
-- Data for Name: AuthToken; Type: TABLE DATA; Schema: public; Owner: saleserp_app
--

COPY public."AuthToken" (id, "userId", "tokenHash", type, "expiresAt", "createdAt") FROM stdin;
\.


--
-- TOC entry 4232 (class 0 OID 24699)
-- Dependencies: 223
-- Data for Name: Category; Type: TABLE DATA; Schema: public; Owner: saleserp_app
--

COPY public."Category" (id, "organizationId", name, "createdAt", "updatedAt") FROM stdin;
\.


--
-- TOC entry 4237 (class 0 OID 24743)
-- Dependencies: 228
-- Data for Name: Customer; Type: TABLE DATA; Schema: public; Owner: saleserp_app
--

COPY public."Customer" (id, "organizationId", "firstName", "lastName", email, phone, notes, "createdAt", "updatedAt", "archivedAt", "loyaltyPoints") FROM stdin;
\.


--
-- TOC entry 4265 (class 0 OID 25577)
-- Dependencies: 256
-- Data for Name: CustomerLoyaltyTransaction; Type: TABLE DATA; Schema: public; Owner: saleserp_app
--

COPY public."CustomerLoyaltyTransaction" (id, "organizationId", "customerId", "orderId", "refundId", type, "pointsDelta", reason, "createdAt") FROM stdin;
\.


--
-- TOC entry 4273 (class 0 OID 25845)
-- Dependencies: 264
-- Data for Name: EmployeeInvitation; Type: TABLE DATA; Schema: public; Owner: saleserp_app
--

COPY public."EmployeeInvitation" (id, "organizationId", "invitedById", email, role, "storeIds", "registerIds", "tokenHash", "expiresAt", "createdAt") FROM stdin;
\.


--
-- TOC entry 4266 (class 0 OID 25617)
-- Dependencies: 257
-- Data for Name: GiftCard; Type: TABLE DATA; Schema: public; Owner: saleserp_app
--

COPY public."GiftCard" (id, "organizationId", "codeHash", "codeLastFour", "initialBalance", balance, active, "expiresAt", "createdById", "createdAt", "updatedAt") FROM stdin;
cmwaibnap001h01pgafbn9l7o	cmwaiblve001501pgbepc1136	c76dee2f322481eac930a2b2f9bcf55f41a457d0e92e426b818312195b2677ce	F257	5.00	2.77	t	\N	cmwaiblvd001401pgwto8faaw	2026-11-10 09:48:03.122	2026-11-10 09:48:04.532
cmwaigaf7003r01pgia9bhjir	cmwaig8oo003f01pgv0mtrwwl	b4fd1caba6f9b499be0360d8e7dcaebd563b014ce8db5aeeebd780b9304b6405	B695	5.00	2.77	t	\N	cmwaig8om003e01pguo7m647g	2026-11-10 09:51:39.715	2026-11-10 09:51:41.086
cmwaigyc0007901pgap5gm4yi	cmwaigwjq006x01pg31heybci	8da056c59d716e6caf89fc0efa9abe5c8b229d8a03dc92faa0ee2e917558f449	F7F4	5.00	2.77	t	\N	cmwaigwjp006w01pg975n2vhw	2026-11-10 09:52:10.704	2026-11-10 09:52:12.167
cmwaiiu3200bt01pg1rannw8d	cmwaiisg700bh01pgby6qtij5	6222f086a5523cb89542e76dae9cd5d51c2cc9e9fb79f51d7835ac4e72c7e4ce	2A6E	5.00	2.77	t	\N	cmwaiisg500bg01pgi1qtrtwt	2026-11-10 09:53:38.51	2026-11-10 09:53:39.933
cmwaijn5k00fq01pggbdv2cff	cmwaijl6v00fe01pgzb587ypk	3ec1a35b711e6d8c17976249a23b6f92df23a6c958d1a7c215a68458b5528e6d	7635	5.00	2.77	t	\N	cmwaijl6u00fd01pg1p105tfj	2026-11-10 09:54:16.184	2026-11-10 09:54:17.615
\.


--
-- TOC entry 4267 (class 0 OID 25626)
-- Dependencies: 258
-- Data for Name: GiftCardTransaction; Type: TABLE DATA; Schema: public; Owner: saleserp_app
--

COPY public."GiftCardTransaction" (id, "organizationId", "giftCardId", "orderId", "refundId", type, "amountDelta", "createdById", "createdAt") FROM stdin;
cmwaibnas001i01pgqux6l1n5	cmwaiblve001501pgbepc1136	cmwaibnap001h01pgafbn9l7o	\N	\N	ISSUE	5.00	cmwaiblvd001401pgwto8faaw	2026-11-10 09:48:03.124
cmwaibnwi001r01pg0ep365mg	cmwaiblve001501pgbepc1136	cmwaibnap001h01pgafbn9l7o	cmwaibnsy001m01pgcki84lae	\N	REDEEM	-5.00	cmwaiblvd001401pgwto8faaw	2026-11-10 09:48:03.906
cmwaibo64001w01pgeowvty5n	cmwaiblve001501pgbepc1136	cmwaibnap001h01pgafbn9l7o	\N	cmwaibo5y001v01pgk7t8k4a7	REFUND	0.27	cmwaiblvd001401pgwto8faaw	2026-11-10 09:48:04.252
cmwaibodx001z01pg3bj6cq3e	cmwaiblve001501pgbepc1136	cmwaibnap001h01pgafbn9l7o	\N	cmwaibodt001y01pgzy5r33h9	REFUND	2.50	cmwaiblvd001401pgwto8faaw	2026-11-10 09:48:04.533
cmwaigaf9003s01pgtt20p7sz	cmwaig8oo003f01pgv0mtrwwl	cmwaigaf7003r01pgia9bhjir	\N	\N	ISSUE	5.00	cmwaig8om003e01pguo7m647g	2026-11-10 09:51:39.717
cmwaigb06004101pg4yldc2ti	cmwaig8oo003f01pgv0mtrwwl	cmwaigaf7003r01pgia9bhjir	cmwaigawh003w01pgbw8cfjs5	\N	REDEEM	-5.00	cmwaig8om003e01pguo7m647g	2026-11-10 09:51:40.471
cmwaigbae004601pgcmpz9x8x	cmwaig8oo003f01pgv0mtrwwl	cmwaigaf7003r01pgia9bhjir	\N	cmwaigbab004501pg4chvb5q6	REFUND	0.27	cmwaig8om003e01pguo7m647g	2026-11-10 09:51:40.838
cmwaigbha004901pg7i6bwmch	cmwaig8oo003f01pgv0mtrwwl	cmwaigaf7003r01pgia9bhjir	\N	cmwaigbh8004801pg6mii21ub	REFUND	2.50	cmwaig8om003e01pguo7m647g	2026-11-10 09:51:41.086
cmwaigyc3007a01pgjns0d7ux	cmwaigwjq006x01pg31heybci	cmwaigyc0007901pgap5gm4yi	\N	\N	ISSUE	5.00	cmwaigwjp006w01pg975n2vhw	2026-11-10 09:52:10.707
cmwaigz1n007j01pgo10pwx9f	cmwaigwjq006x01pg31heybci	cmwaigyc0007901pgap5gm4yi	cmwaigyw0007e01pggje0jfqt	\N	REDEEM	-5.00	cmwaigwjp006w01pg975n2vhw	2026-11-10 09:52:11.627
cmwaigz9t007o01pgz0ylwx3n	cmwaigwjq006x01pg31heybci	cmwaigyc0007901pgap5gm4yi	\N	cmwaigz9q007n01pgeucc7nu1	REFUND	0.27	cmwaigwjp006w01pg975n2vhw	2026-11-10 09:52:11.921
cmwaigzgo007r01pg0tnvq8qa	cmwaigwjq006x01pg31heybci	cmwaigyc0007901pgap5gm4yi	\N	cmwaigzgl007q01pgwzzjks6e	REFUND	2.50	cmwaigwjp006w01pg975n2vhw	2026-11-10 09:52:12.168
cmwaiiu3300bu01pgcao8rm37	cmwaiisg700bh01pgby6qtij5	cmwaiiu3200bt01pg1rannw8d	\N	\N	ISSUE	5.00	cmwaiisg500bg01pgi1qtrtwt	2026-11-10 09:53:38.511
cmwaiiuqf00c301pgh4aky3ll	cmwaiisg700bh01pgby6qtij5	cmwaiiu3200bt01pg1rannw8d	cmwaiiuma00by01pgdgc8r126	\N	REDEEM	-5.00	cmwaiisg500bg01pgi1qtrtwt	2026-11-10 09:53:39.351
cmwaiiuyp00c801pgzbbrcgik	cmwaiisg700bh01pgby6qtij5	cmwaiiu3200bt01pg1rannw8d	\N	cmwaiiuyk00c701pgdzmz27g6	REFUND	0.27	cmwaiisg500bg01pgi1qtrtwt	2026-11-10 09:53:39.649
cmwaiiv6l00cb01pgk9dnfy25	cmwaiisg700bh01pgby6qtij5	cmwaiiu3200bt01pg1rannw8d	\N	cmwaiiv6g00ca01pgzb339kb9	REFUND	2.50	cmwaiisg500bg01pgi1qtrtwt	2026-11-10 09:53:39.933
cmwaijn5n00fr01pgbjwv80iv	cmwaijl6v00fe01pgzb587ypk	cmwaijn5k00fq01pggbdv2cff	\N	\N	ISSUE	5.00	cmwaijl6u00fd01pg1p105tfj	2026-11-10 09:54:16.187
cmwaijnv800g001pgrkcb650b	cmwaijl6v00fe01pgzb587ypk	cmwaijn5k00fq01pggbdv2cff	cmwaijnrr00fv01pgah32ivs1	\N	REDEEM	-5.00	cmwaijl6u00fd01pg1p105tfj	2026-11-10 09:54:17.108
cmwaijo3900g501pgwd5tsprx	cmwaijl6v00fe01pgzb587ypk	cmwaijn5k00fq01pggbdv2cff	\N	cmwaijo3500g401pggwjahh32	REFUND	0.27	cmwaijl6u00fd01pg1p105tfj	2026-11-10 09:54:17.397
cmwaijo9b00g801pg9qle0bda	cmwaijl6v00fe01pgzb587ypk	cmwaijn5k00fq01pggbdv2cff	\N	cmwaijo9900g701pg5ua35xnj	REFUND	2.50	cmwaijl6u00fd01pg1p105tfj	2026-11-10 09:54:17.615
\.


--
-- TOC entry 4271 (class 0 OID 25773)
-- Dependencies: 262
-- Data for Name: InAppNotification; Type: TABLE DATA; Schema: public; Owner: saleserp_app
--

COPY public."InAppNotification" (id, "organizationId", "storeId", "membershipId", type, "eventKey", title, body, href, "createdAt", "readAt", "emailAttemptAt", "emailSentAt", "emailSuppressedAt") FROM stdin;
\.


--
-- TOC entry 4235 (class 0 OID 24725)
-- Dependencies: 226
-- Data for Name: InventoryLevel; Type: TABLE DATA; Schema: public; Owner: saleserp_app
--

COPY public."InventoryLevel" (id, "organizationId", "storeId", "variantId", quantity, reserved, "reorderPoint", "updatedAt") FROM stdin;
cmwahq9cb000e01mkkd8sl1e7	cmwahq7xb000701mkcfcdzwd8	cmwahq7xj000901mkz86uiqr5	cmwahq9c3000d01mk6ny9xglp	8	0	5	2026-11-10 09:31:26.861
cmwahqcpv000y01mkuokfskmk	cmwahqbdd000r01mkhhtzbprt	cmwahqbdf000t01mkwfx3mvy9	cmwahqcps000x01mk52zkm4hb	5	0	5	2026-11-10 09:31:29.635
cmwahqgy7001b01mk9xq0ji2d	cmwahqfss001401mkz6brfi77	cmwahqfst001601mksa4f98lc	cmwahqgy4001a01mkh1m1gheo	3	0	5	2026-11-10 09:31:35.119
cmwahr689001q01mkfw3tklic	cmwahr4s0001h01mkysk1g2tj	cmwahr4s2001j01mkw0h53qo7	cmwahr687001p01mk23lpwbur	25	0	5	2026-11-10 09:32:08.453
cmwahrerr002901mkznwnkx1g	cmwahrdgb002201mk0v5dwnm1	cmwahrdgd002401mkr3nmk74u	cmwahrero002801mk7oud9p58	8	0	5	2026-11-10 09:32:19.729
cmwahrgvj002t01mkdkrvrvul	cmwahrfxv002m01mk8ckutzvx	cmwahrfxx002o01mkidqaft0w	cmwahrgvi002s01mk30ozcov7	5	0	5	2026-11-10 09:32:21.679
cmwahrl25003601mk3spl3i5o	cmwahrjuu002z01mktakod19x	cmwahrjux003101mk568coob7	cmwahrl23003501mkt4v09xm6	3	0	5	2026-11-10 09:32:27.101
cmwahs9pi003l01mk37bomn5u	cmwahs8au003c01mk3zdskrl9	cmwahs8ay003e01mk81y69crt	cmwahs9pf003k01mkd080vugt	25	0	5	2026-11-10 09:32:59.658
cmwaigdf7004o01pg1j4qub0y	cmwaigc75004f01pg3es7l5jl	cmwaigc77004h01pg05lcbt7g	cmwaigdf3004n01pg6p43okic	22	0	5	2026-11-10 09:51:46.834
cmwahwmwj004401mkhyvc25ao	cmwahwlgx003x01mkelb94jdu	cmwahwlh1003z01mk5k8szpbb	cmwahwmwd004301mkl2zf0ul5	8	0	5	2026-11-10 09:36:24.046
cmwahwq2e004o01mkr26925zx	cmwahwoqy004h01mkosccptw3	cmwahwor0004j01mkmetx240m	cmwahwq2a004n01mkvfyh3xgx	4	0	5	2026-11-10 09:36:27.749
cmwahwssl005801mkhp16ripr	cmwahwr8z005101mksvhxw7ha	cmwahwr91005301mk3rn80y98	cmwahwssi005701mkh0eb49ef	3	0	5	2026-11-10 09:36:30.405
cmwahxhxq005n01mkswkrjhxr	cmwahxgjq005e01mk1jh3ytrw	cmwahxgjt005g01mk2foi7l07	cmwahxhxn005m01mkxg8a9xx5	22	0	5	2026-11-10 09:37:06.008
cmwaigse5006001pgffgpwjet	cmwaigr27005t01pgr1k4pu3r	cmwaigr28005v01pg3asfcepf	cmwaigse2005z01pgfi953zzf	8	0	5	2026-11-10 09:52:03.77
cmwaibh3u000801pgv1x12z10	cmwaibfot000101pgxf3f38z0	cmwaibfp1000301pgh7jnowg3	cmwaibh3l000701pg0afjmblg	8	0	5	2026-11-10 09:47:56.886
cmwaibkml000s01pgi7awnstt	cmwaibjce000l01pg4sbb6oms	cmwaibjcj000n01pgmbf231cu	cmwaibkmi000r01pgspb4fcg7	4	0	5	2026-11-10 09:48:00.572
cmwaibmtc001c01pgl3r9j78z	cmwaiblve001501pgbepc1136	cmwaiblvf001701pg6o5pqii3	cmwaibmt9001b01pgnihq6w0e	2	0	5	2026-11-10 09:48:04.541
cmwaigups006k01pghj6ayzxu	cmwaigtkk006d01pgpy03dx19	cmwaigtkl006f01pg8zzo0q04	cmwaigupq006j01pgpc12wiiy	4	0	5	2026-11-10 09:52:07.58
cmwaig4ej002i01pglhj202sk	cmwaig35a002b01pgf3gtnedg	cmwaig35b002d01pgwo7pazh8	cmwaig4ei002h01pgmwxyihe2	8	0	5	2026-11-10 09:51:32.689
cmwaig6kv003201pgsvbpjcvm	cmwaig5mp002v01pgxqnw6q8w	cmwaig5mq002x01pgpewvbitd	cmwaig6kt003101pgmnkg6nzk	4	0	5	2026-11-10 09:51:36.416
cmwaig9yn003m01pgjoqhcy3i	cmwaig8oo003f01pgv0mtrwwl	cmwaig8oq003h01pg52w7kv7t	cmwaig9yl003l01pgneteyckm	2	0	5	2026-11-10 09:51:41.091
cmwaigxvc007401pgyvu6uocu	cmwaigwjq006x01pg31heybci	cmwaigwjs006z01pghpv4rhtr	cmwaigxv9007301pg2hife6cx	2	0	5	2026-11-10 09:52:12.172
cmwaiiwz400cq01pgiy9w1iw5	cmwaiivw800ch01pg4pk3hhtp	cmwaiivwb00cj01pghjc96170	cmwaiiwz300cp01pg7sfa3ylo	22	0	5	2026-11-10 09:53:44.593
cmwaih1bb008601pgtv0vt6ld	cmwaih06g007x01pgtkf9eupe	cmwaih06h007z01pgvrpcis48	cmwaih1ba008501pgl24frmfw	22	0	5	2026-11-10 09:52:17.651
cmwaiio2400ak01pg5o1t34v2	cmwaiimqw00ad01pg1n6dlk9s	cmwaiimqy00af01pg7i56f32l	cmwaiio2200aj01pgw5hdlmj5	8	0	5	2026-11-10 09:53:31.48
cmwaiiqle00b401pgt2vh5er9	cmwaiip9r00ax01pg9jg9qxop	cmwaiip9t00az01pgd2aa0u01	cmwaiiqlb00b301pgc64hefi3	4	0	5	2026-11-10 09:53:34.944
cmwaijh4600eh01pgglgqzyj4	cmwaijg7600ea01pgxa6gtkxz	cmwaijg7800ec01pg19qomv9z	cmwaijh4500eg01pg877d8ld9	8	0	5	2026-11-10 09:54:09.134
cmwaiitkj00bo01pgwkylzrrx	cmwaiisg700bh01pgby6qtij5	cmwaiisg900bj01pg1d4045iw	cmwaiitkh00bn01pg232r0mg7	2	0	5	2026-11-10 09:53:39.939
cmwaijjz700f101pgqzlqbk5b	cmwaijiqo00eu01pg5eqghgte	cmwaijiqx00ew01pgkbovfnh7	cmwaijjz500f001pg5x16fxeo	4	0	5	2026-11-10 09:54:13.024
pg_dump: processing data for table "public.AuthToken"
pg_dump: dumping contents of table "public.AuthToken"
cmwaijmiy00fl01pgwuyfjeus	cmwaijl6v00fe01pgzb587ypk	cmwaijl6w00fg01pgvmns9z98	cmwaijmiw00fk01pg1xof4qqp	2	0	5	2026-11-10 09:54:17.62
cmwaijq4r00gn01pg88sneovi	cmwaijozf00ge01pgp6xsvv6u	cmwaijozh00gg01pg5vz62wuy	cmwaijq4o00gm01pgccclyon4	22	0	5	2026-11-10 09:54:22.217
\.


--
-- TOC entry 4236 (class 0 OID 24735)
-- Dependencies: 227
-- Data for Name: InventoryMovement; Type: TABLE DATA; Schema: public; Owner: saleserp_app
--

COPY public."InventoryMovement" (id, "organizationId", "storeId", "variantId", "createdById", type, "quantityDelta", reason, reference, "createdAt") FROM stdin;
cmwahq9cg000f01mkm2g5s898	cmwahq7xb000701mkcfcdzwd8	cmwahq7xj000901mkz86uiqr5	cmwahq9c3000d01mk6ny9xglp	cmwahq7x1000601mkrnnbiopi	RECEIPT	10	Opening stock	cmwahq9bw000c01mkyqojwqhc	2026-11-10 09:31:25.264
cmwahqakv000n01mko62fxjcu	cmwahq7xb000701mkcfcdzwd8	cmwahq7xj000901mkz86uiqr5	cmwahq9c3000d01mk6ny9xglp	cmwahq7x1000601mkrnnbiopi	SALE	-2	POS sale #1	cmwahqag0000j01mk3gkr0el7	2026-11-10 09:31:26.863
cmwahqcpx000z01mkdojq6ybd	cmwahqbdd000r01mkhhtzbprt	cmwahqbdf000t01mkwfx3mvy9	cmwahqcps000x01mk52zkm4hb	cmwahqbdc000q01mkwmkux8uf	RECEIPT	5	Opening stock	cmwahqcpr000w01mknjijx211	2026-11-10 09:31:29.637
cmwahqgya001c01mkp7wkjb8s	cmwahqfss001401mkz6brfi77	cmwahqfst001601mksa4f98lc	cmwahqgy4001a01mkh1m1gheo	cmwahqfsr001301mk4m1ybsl1	RECEIPT	3	Opening stock	cmwahqgy3001901mkgy2i2t65	2026-11-10 09:31:35.122
cmwahr68a001r01mk04ko7isn	cmwahr4s0001h01mkysk1g2tj	cmwahr4s2001j01mkw0h53qo7	cmwahr687001p01mk23lpwbur	cmwahr4rx001g01mky6l3xekq	RECEIPT	5	Opening stock	cmwahr686001o01mke62x1v9b	2026-11-10 09:32:07.882
cmwahr6o6001x01mkw49gbvpu	cmwahr4s0001h01mkysk1g2tj	cmwahr4s2001j01mkw0h53qo7	cmwahr687001p01mk23lpwbur	cmwahr4rx001g01mky6l3xekq	RECEIPT	20	Purchase order #1 received	cmwahr6is001t01mk612nmr6c	2026-11-10 09:32:08.454
cmwahrers002a01mk2cgy277y	cmwahrdgb002201mk0v5dwnm1	cmwahrdgd002401mkr3nmk74u	cmwahrero002801mk7oud9p58	cmwahrdg9002101mkeapg6xha	RECEIPT	10	Opening stock	cmwahrern002701mko75jypqc	2026-11-10 09:32:18.952
cmwahrfde002i01mkwv83uh2y	cmwahrdgb002201mk0v5dwnm1	cmwahrdgd002401mkr3nmk74u	cmwahrero002801mk7oud9p58	cmwahrdg9002101mkeapg6xha	SALE	-2	POS sale #1	cmwahrf9s002e01mkt4wne150	2026-11-10 09:32:19.73
cmwahrgvk002u01mkl5giqov4	cmwahrfxv002m01mk8ckutzvx	cmwahrfxx002o01mkidqaft0w	cmwahrgvi002s01mk30ozcov7	cmwahrfxu002l01mk0wtk9j4g	RECEIPT	5	Opening stock	cmwahrgvh002r01mk4kdnxrty	2026-11-10 09:32:21.68
cmwahrl26003701mkpl9yy7o8	cmwahrjuu002z01mktakod19x	cmwahrjux003101mk568coob7	cmwahrl23003501mkt4v09xm6	cmwahrjus002y01mkaona9cfq	RECEIPT	3	Opening stock	cmwahrl22003401mkgsl7kdjw	2026-11-10 09:32:27.102
cmwahs9pk003m01mk4aqu9mlu	cmwahs8au003c01mk3zdskrl9	cmwahs8ay003e01mk81y69crt	cmwahs9pf003k01mkd080vugt	cmwahs8ar003b01mk1kxlbf91	RECEIPT	5	Opening stock	cmwahs9pe003j01mky2cerjn4	2026-11-10 09:32:59.048
cmwahsa6j003s01mk7mk5zb6s	cmwahs8au003c01mk3zdskrl9	cmwahs8ay003e01mk81y69crt	cmwahs9pf003k01mkd080vugt	cmwahs8ar003b01mk1kxlbf91	RECEIPT	20	Purchase order #1 received	cmwahs9zg003o01mk6nh5id99	2026-11-10 09:32:59.659
cmwahwmwm004501mkm73t6q6t	cmwahwlgx003x01mkelb94jdu	cmwahwlh1003z01mk5k8szpbb	cmwahwmwd004301mkl2zf0ul5	cmwahwlgo003w01mkm1jx2z3b	RECEIPT	10	Opening stock	cmwahwmwa004201mkr4s8nn0l	2026-11-10 09:36:22.774
cmwahwnvz004d01mk3j3fib1c	cmwahwlgx003x01mkelb94jdu	cmwahwlh1003z01mk5k8szpbb	cmwahwmwd004301mkl2zf0ul5	cmwahwlgo003w01mkm1jx2z3b	SALE	-2	POS sale #1	cmwahwnrf004901mkznupjm4d	2026-11-10 09:36:24.047
cmwahwq2f004p01mk8azdbyoq	cmwahwoqy004h01mkosccptw3	cmwahwor0004j01mkmetx240m	cmwahwq2a004n01mkvfyh3xgx	cmwahwoqx004g01mk927j3e0z	RECEIPT	5	Opening stock	cmwahwq29004m01mkf3y20sgp	2026-11-10 09:36:26.871
cmwahwqqu004x01mkg7fybj8t	cmwahwoqy004h01mkosccptw3	cmwahwor0004j01mkmetx240m	cmwahwq2a004n01mkvfyh3xgx	cmwahwoqx004g01mk927j3e0z	SALE	-1	POS sale #1	cmwahwqmr004t01mkkylnez2l	2026-11-10 09:36:27.75
cmwahwssn005901mk25c5sxqe	cmwahwr8z005101mksvhxw7ha	cmwahwr91005301mk3rn80y98	cmwahwssi005701mkh0eb49ef	cmwahwr8y005001mk881edqoj	RECEIPT	3	Opening stock	cmwahwssg005601mkakoobinn	2026-11-10 09:36:30.407
cmwahxhxq005o01mk8ms95f5v	cmwahxgjq005e01mk1jh3ytrw	cmwahxgjt005g01mk2foi7l07	cmwahxhxn005m01mkxg8a9xx5	cmwahxgjo005d01mkcqo1kgsh	RECEIPT	5	Opening stock	cmwahxhxm005l01mkgfgdc5x8	2026-11-10 09:37:02.991
cmwahxic7005u01mkkwsl6e3u	cmwahxgjq005e01mk1jh3ytrw	cmwahxgjt005g01mk2foi7l07	cmwahxhxn005m01mkxg8a9xx5	cmwahxgjo005d01mkcqo1kgsh	RECEIPT	20	Purchase order #1 received	cmwahxi7q005q01mk4fcciqqz	2026-11-10 09:37:03.511
cmwahxio2006001mkey6m1dql	cmwahxgjq005e01mk1jh3ytrw	cmwahxgjt005g01mk2foi7l07	cmwahxhxn005m01mkxg8a9xx5	cmwahxgjo005d01mkcqo1kgsh	SUPPLIER_RETURN	-1	Return to supplier for purchase order #1: E2E damaged supplier stock	cmwahxinz005y01mk6706qxwb	2026-11-10 09:37:03.938
cmwahxk9m006c01mka220pgee	cmwahxgjq005e01mk1jh3ytrw	cmwahxgjt005g01mk2foi7l07	cmwahxhxn005m01mkxg8a9xx5	cmwahxgjo005d01mkcqo1kgsh	SALE	-2	POS sale #1	cmwahxk4y006801mkwflc9raf	2026-11-10 09:37:06.01
cmwaibh41000901pgpf4c2n9d	cmwaibfot000101pgxf3f38z0	cmwaibfp1000301pgh7jnowg3	cmwaibh3l000701pg0afjmblg	cmwaibfon000001pggm05pspr	RECEIPT	10	Opening stock	cmwaibh3g000601pglznr4xh9	2026-11-10 09:47:55.105
cmwaibihk000h01pgu5wqf3o6	cmwaibfot000101pgxf3f38z0	cmwaibfp1000301pgh7jnowg3	cmwaibh3l000701pg0afjmblg	cmwaibfon000001pggm05pspr	SALE	-2	POS sale #1	cmwaibi9w000d01pgdu09fwtc	2026-11-10 09:47:56.888
pg_dump: processing data for table "public.Category"
pg_dump: dumping contents of table "public.Category"
pg_dump: processing data for table "public.Customer"
pg_dump: dumping contents of table "public.Customer"
pg_dump: processing data for table "public.CustomerLoyaltyTransaction"
pg_dump: dumping contents of table "public.CustomerLoyaltyTransaction"
pg_dump: processing data for table "public.EmployeeInvitation"
pg_dump: dumping contents of table "public.EmployeeInvitation"
pg_dump: processing data for table "public.GiftCard"
cmwaibkmm000t01pglittndoy	cmwaibjce000l01pg4sbb6oms	cmwaibjcj000n01pgmbf231cu	cmwaibkmi000r01pgspb4fcg7	cmwaibjcb000k01pgp9w783uc	RECEIPT	5	Opening stock	cmwaibkmh000q01pgsy1qtqg7	2026-11-10 09:47:59.662
cmwaiblbx001101pgo48we8lt	cmwaibjce000l01pg4sbb6oms	cmwaibjcj000n01pgmbf231cu	cmwaibkmi000r01pgspb4fcg7	cmwaibjcb000k01pgp9w783uc	SALE	-1	POS sale #1	cmwaibl86000x01pg2af64awd	2026-11-10 09:48:00.573
cmwaibmtd001d01pg9j3i1hyf	cmwaiblve001501pgbepc1136	cmwaiblvf001701pg6o5pqii3	cmwaibmt9001b01pgnihq6w0e	cmwaiblvd001401pgwto8faaw	RECEIPT	3	Opening stock	cmwaibmt8001a01pgtf1d1l5h	2026-11-10 09:48:02.497
cmwaibnwb001q01pgulboawas	cmwaiblve001501pgbepc1136	cmwaiblvf001701pg6o5pqii3	cmwaibmt9001b01pgnihq6w0e	cmwaiblvd001401pgwto8faaw	SALE	-2	POS sale #1	cmwaibnsy001m01pgcki84lae	2026-11-10 09:48:03.899
cmwaiboe6002201pgnqtwhfat	cmwaiblve001501pgbepc1136	cmwaiblvf001701pg6o5pqii3	cmwaibmt9001b01pgnihq6w0e	cmwaiblvd001401pgwto8faaw	RETURN	1	Customer return for sale #1: E2E returned item	cmwaiboe1002001pgxm71pv7q	2026-11-10 09:48:04.542
cmwaig4ek002j01pgwu8wua2a	cmwaig35a002b01pgf3gtnedg	cmwaig35b002d01pgwo7pazh8	cmwaig4ei002h01pgmwxyihe2	cmwaig359002a01pgt2arwo9p	RECEIPT	10	Opening stock	cmwaig4eh002g01pgir9ij417	2026-11-10 09:51:31.916
cmwaig502002r01pgaqyemeww	cmwaig35a002b01pgf3gtnedg	cmwaig35b002d01pgwo7pazh8	cmwaig4ei002h01pgmwxyihe2	cmwaig359002a01pgt2arwo9p	SALE	-2	POS sale #1	cmwaig4wp002n01pg57ilht0t	2026-11-10 09:51:32.69
cmwaig6kx003301pgoj6ke6dr	cmwaig5mp002v01pgxqnw6q8w	cmwaig5mq002x01pgpewvbitd	cmwaig6kt003101pgmnkg6nzk	cmwaig5mn002u01pg6zf6i1ej	RECEIPT	5	Opening stock	cmwaig6kr003001pgow08wbo2	2026-11-10 09:51:34.737
cmwaig7vl003b01pgjgdd7e9e	cmwaig5mp002v01pgxqnw6q8w	cmwaig5mq002x01pgpewvbitd	cmwaig6kt003101pgmnkg6nzk	cmwaig5mn002u01pg6zf6i1ej	SALE	-1	POS sale #1	cmwaig7kk003701pgotdqyzm5	2026-11-10 09:51:36.417
cmwaig9yn003n01pgaklhi8jo	cmwaig8oo003f01pgv0mtrwwl	cmwaig8oq003h01pg52w7kv7t	cmwaig9yl003l01pgneteyckm	cmwaig8om003e01pguo7m647g	RECEIPT	3	Opening stock	cmwaig9yl003k01pgfsmnleon	2026-11-10 09:51:39.119
cmwaigb04004001pghkixiqdh	cmwaig8oo003f01pgv0mtrwwl	cmwaig8oq003h01pg52w7kv7t	cmwaig9yl003l01pgneteyckm	cmwaig8om003e01pguo7m647g	SALE	-2	POS sale #1	cmwaigawh003w01pgbw8cfjs5	2026-11-10 09:51:40.468
cmwaigbhg004c01pgpbuath2i	cmwaig8oo003f01pgv0mtrwwl	cmwaig8oq003h01pg52w7kv7t	cmwaig9yl003l01pgneteyckm	cmwaig8om003e01pguo7m647g	RETURN	1	Customer return for sale #1: E2E returned item	cmwaigbhd004a01pgeltgpzx8	2026-11-10 09:51:41.092
cmwaigdf8004p01pg60c51a4w	cmwaigc75004f01pg3es7l5jl	cmwaigc77004h01pg05lcbt7g	cmwaigdf3004n01pg6p43okic	cmwaigc75004e01pgbcnzn5hg	RECEIPT	5	Opening stock	cmwaigdf2004m01pgcflv4qun	2026-11-10 09:51:43.604
cmwaigea4004v01pgokjqfxfv	cmwaigc75004f01pg3es7l5jl	cmwaigc77004h01pg05lcbt7g	cmwaigdf3004n01pg6p43okic	cmwaigc75004e01pgbcnzn5hg	RECEIPT	20	Purchase order #1 received	cmwaigdyn004r01pgbhl9apeb	2026-11-10 09:51:44.716
cmwaigeq0005101pgeodtvlig	cmwaigc75004f01pg3es7l5jl	cmwaigc77004h01pg05lcbt7g	cmwaigdf3004n01pg6p43okic	cmwaigc75004e01pgbcnzn5hg	SUPPLIER_RETURN	-1	Return to supplier for purchase order #1: E2E damaged supplier stock	cmwaigepw004z01pgw9n0vigq	2026-11-10 09:51:45.288
cmwaigvx9006t01pgfhyct0wt	cmwaigtkk006d01pgpy03dx19	cmwaigtkl006f01pg8zzo0q04	cmwaigupq006j01pgpc12wiiy	cmwaigtkj006c01pg58sv6ldj	SALE	-1	POS sale #1	cmwaigvre006p01pg6jr0x2f4	2026-11-10 09:52:07.581
cmwaih3p1008v01pgsww23u71	cmwaih06g007x01pgtkf9eupe	cmwaih06h007z01pgvrpcis48	cmwaih1ba008501pgl24frmfw	cmwaih06f007w01pgeobpuo9b	SALE	-2	POS sale #1	cmwaih3k7008r01pgsvhl4naw	2026-11-10 09:52:17.653
cmwaigfwz005d01pg3ebv3gf0	cmwaigc75004f01pg3es7l5jl	cmwaigc77004h01pg05lcbt7g	cmwaigdf3004n01pg6p43okic	cmwaigc75004e01pgbcnzn5hg	SALE	-2	POS sale #1	cmwaigftb005901pgqhkjf15o	2026-11-10 09:51:46.835
cmwaigse6006101pge5plq3vb	cmwaigr27005t01pgr1k4pu3r	cmwaigr28005v01pg3asfcepf	cmwaigse2005z01pgfi953zzf	cmwaigr26005s01pgashbo3u9	RECEIPT	10	Opening stock	cmwaigse0005y01pgeazz756t	2026-11-10 09:52:03.006
cmwaigszf006901pgzgnoklet	cmwaigr27005t01pgr1k4pu3r	cmwaigr28005v01pg3asfcepf	cmwaigse2005z01pgfi953zzf	cmwaigr26005s01pgashbo3u9	SALE	-2	POS sale #1	cmwaigsuq006501pg5s55sbfy	2026-11-10 09:52:03.771
cmwaigupu006l01pggs5qutkt	cmwaigtkk006d01pgpy03dx19	cmwaigtkl006f01pg8zzo0q04	cmwaigupq006j01pgpc12wiiy	cmwaigtkj006c01pg58sv6ldj	RECEIPT	5	Opening stock	cmwaigupp006i01pgp2mbdtv0	2026-11-10 09:52:06.018
cmwaigxve007501pgveohrzle	cmwaigwjq006x01pg31heybci	cmwaigwjs006z01pghpv4rhtr	cmwaigxv9007301pg2hife6cx	cmwaigwjp006w01pg975n2vhw	RECEIPT	3	Opening stock	cmwaigxv8007201pgpqw4vy2b	2026-11-10 09:52:10.106
cmwaigz1j007i01pghx03sy1e	cmwaigwjq006x01pg31heybci	cmwaigwjs006z01pghpv4rhtr	cmwaigxv9007301pg2hife6cx	cmwaigwjp006w01pg975n2vhw	SALE	-2	POS sale #1	cmwaigyw0007e01pggje0jfqt	2026-11-10 09:52:11.623
cmwaigzgu007u01pg219710jp	cmwaigwjq006x01pg31heybci	cmwaigwjs006z01pghpv4rhtr	cmwaigxv9007301pg2hife6cx	cmwaigwjp006w01pg975n2vhw	RETURN	1	Customer return for sale #1: E2E returned item	cmwaigzgp007s01pg0t8eti00	2026-11-10 09:52:12.174
cmwaih1bc008701pgbl15cwda	cmwaih06g007x01pgtkf9eupe	cmwaih06h007z01pgvrpcis48	cmwaih1ba008501pgl24frmfw	cmwaih06f007w01pgeobpuo9b	RECEIPT	5	Opening stock	cmwaih1b9008401pg9vndm5nk	2026-11-10 09:52:14.568
cmwaih230008j01pgueuq8y2h	cmwaih06g007x01pgtkf9eupe	cmwaih06h007z01pgvrpcis48	cmwaih1ba008501pgl24frmfw	cmwaih06f007w01pgeobpuo9b	SUPPLIER_RETURN	-1	Return to supplier for purchase order #1: E2E damaged supplier stock	cmwaih22y008h01pgylsadvti	2026-11-10 09:52:15.564
cmwaih1qm008d01pgfub1bfx9	cmwaih06g007x01pgtkf9eupe	cmwaih06h007z01pgvrpcis48	cmwaih1ba008501pgl24frmfw	cmwaih06f007w01pgeobpuo9b	RECEIPT	20	Purchase order #1 received	cmwaih1kz008901pg3hvkacy7	2026-11-10 09:52:15.118
cmwaiio2500al01pgt79v57j0	cmwaiimqw00ad01pg1n6dlk9s	cmwaiimqy00af01pg7i56f32l	cmwaiio2200aj01pgw5hdlmj5	cmwaiimqv00ac01pgyget1wg9	RECEIPT	10	Opening stock	cmwaiio2000ai01pgrilirtkm	2026-11-10 09:53:30.701
cmwaiiont00at01pg8kzkvqhk	cmwaiimqw00ad01pg1n6dlk9s	cmwaiimqy00af01pg7i56f32l	cmwaiio2200aj01pgw5hdlmj5	cmwaiimqv00ac01pgyget1wg9	SALE	-2	POS sale #1	cmwaiioji00ap01pg2q6nr17i	2026-11-10 09:53:31.481
cmwaiiqlf00b501pgmtc2cnco	cmwaiip9r00ax01pg9jg9qxop	cmwaiip9t00az01pgd2aa0u01	cmwaiiqlb00b301pgc64hefi3	cmwaiip9q00aw01pghcj9zt31	RECEIPT	5	Opening stock	cmwaiiql900b201pgbfcurjak	2026-11-10 09:53:33.987
cmwaiirc100bd01pgnrp4c69t	cmwaiip9r00ax01pg9jg9qxop	cmwaiip9t00az01pgd2aa0u01	cmwaiiqlb00b301pgc64hefi3	cmwaiip9q00aw01pghcj9zt31	SALE	-1	POS sale #1	cmwaiir6m00b901pgmbs2wqxz	2026-11-10 09:53:34.945
cmwaiitkj00bp01pgqk8j4jh4	cmwaiisg700bh01pgby6qtij5	cmwaiisg900bj01pg1d4045iw	cmwaiitkh00bn01pg232r0mg7	cmwaiisg500bg01pgi1qtrtwt	RECEIPT	3	Opening stock	cmwaiitkg00bm01pgesfuv0lz	2026-11-10 09:53:37.843
cmwaiiuqc00c201pgvan1gvov	cmwaiisg700bh01pgby6qtij5	cmwaiisg900bj01pg1d4045iw	cmwaiitkh00bn01pg232r0mg7	cmwaiisg500bg01pgi1qtrtwt	SALE	-2	POS sale #1	cmwaiiuma00by01pgdgc8r126	2026-11-10 09:53:39.348
cmwaiiv6r00ce01pgfsrcma38	cmwaiisg700bh01pgby6qtij5	cmwaiisg900bj01pg1d4045iw	cmwaiitkh00bn01pg232r0mg7	cmwaiisg500bg01pgi1qtrtwt	RETURN	1	Customer return for sale #1: E2E returned item	cmwaiiv6o00cc01pg9eh9kiys	2026-11-10 09:53:39.939
cmwaiiwz500cr01pggswj6n1k	cmwaiivw800ch01pg4pk3hhtp	cmwaiivwb00cj01pghjc96170	cmwaiiwz300cp01pg7sfa3ylo	cmwaiivw700cg01pgsiq6fmws	RECEIPT	5	Opening stock	cmwaiiwz300co01pglqclnk0a	2026-11-10 09:53:42.257
cmwaiixeh00cx01pghdqtm5kt	cmwaiivw800ch01pg4pk3hhtp	cmwaiivwb00cj01pghjc96170	cmwaiiwz300cp01pg7sfa3ylo	cmwaiivw700cg01pgsiq6fmws	RECEIPT	20	Purchase order #1 received	cmwaiix9100ct01pgz5iyxfal	2026-11-10 09:53:42.809
cmwaiixt600d301pg16idoplw	cmwaiivw800ch01pg4pk3hhtp	cmwaiivwb00cj01pghjc96170	cmwaiiwz300cp01pg7sfa3ylo	cmwaiivw700cg01pgsiq6fmws	SUPPLIER_RETURN	-1	Return to supplier for purchase order #1: E2E damaged supplier stock	cmwaiixt300d101pgrx13pysn	2026-11-10 09:53:43.338
cmwaiiys200df01pga6a079df	cmwaiivw800ch01pg4pk3hhtp	cmwaiivwb00cj01pghjc96170	cmwaiiwz300cp01pg7sfa3ylo	cmwaiivw700cg01pgsiq6fmws	SALE	-2	POS sale #1	cmwaiiypd00db01pgm7gwrnma	2026-11-10 09:53:44.594
cmwaijh4700ei01pging9izw9	cmwaijg7600ea01pgxa6gtkxz	cmwaijg7800ec01pg19qomv9z	cmwaijh4500eg01pg877d8ld9	cmwaijg7600e901pglm79xjh3	RECEIPT	10	Opening stock	cmwaijh4400ef01pg029cas8i	2026-11-10 09:54:08.359
cmwaijhpr00eq01pgsfdkpvsi	cmwaijg7600ea01pgxa6gtkxz	cmwaijg7800ec01pg19qomv9z	cmwaijh4500eg01pg877d8ld9	cmwaijg7600e901pglm79xjh3	SALE	-2	POS sale #1	cmwaijhky00em01pgvbw1qr7r	2026-11-10 09:54:09.135
cmwaijjz800f201pggtqwes50	cmwaijiqo00eu01pg5eqghgte	cmwaijiqx00ew01pgkbovfnh7	cmwaijjz500f001pg5x16fxeo	cmwaijiqi00et01pggdygfbi5	RECEIPT	5	Opening stock	cmwaijjz400ez01pg8giycpco	2026-11-10 09:54:12.068
cmwaijkpu00fa01pgt1hxg4ek	cmwaijiqo00eu01pg5eqghgte	cmwaijiqx00ew01pgkbovfnh7	cmwaijjz500f001pg5x16fxeo	cmwaijiqi00et01pggdygfbi5	SALE	-1	POS sale #1	cmwaijkmq00f601pgnt8sxacc	2026-11-10 09:54:13.026
cmwaijmj000fm01pgxknfagmc	cmwaijl6v00fe01pgzb587ypk	cmwaijl6w00fg01pgvmns9z98	cmwaijmiw00fk01pg1xof4qqp	cmwaijl6u00fd01pg1p105tfj	RECEIPT	3	Opening stock	cmwaijmiv00fj01pgl9ufrd3u	2026-11-10 09:54:15.372
cmwaijnv600fz01pgb5q6sxsm	cmwaijl6v00fe01pgzb587ypk	cmwaijl6w00fg01pgvmns9z98	cmwaijmiw00fk01pg1xof4qqp	cmwaijl6u00fd01pg1p105tfj	SALE	-2	POS sale #1	cmwaijnrr00fv01pgah32ivs1	2026-11-10 09:54:17.106
cmwaijo9g00gb01pgne82vdl1	cmwaijl6v00fe01pgzb587ypk	cmwaijl6w00fg01pgvmns9z98	cmwaijmiw00fk01pg1xof4qqp	cmwaijl6u00fd01pg1p105tfj	RETURN	1	Customer return for sale #1: E2E returned item	cmwaijo9d00g901pg8nxskaqd	2026-11-10 09:54:17.62
cmwaijq4r00go01pgwlfstrnr	cmwaijozf00ge01pgp6xsvv6u	cmwaijozh00gg01pg5vz62wuy	cmwaijq4o00gm01pgccclyon4	cmwaijoze00gd01pgl3zl1j13	RECEIPT	5	Opening stock	cmwaijq4o00gl01pgcwuaa2l1	2026-11-10 09:54:20.043
cmwaijqip00gu01pge890q8uq	cmwaijozf00ge01pgp6xsvv6u	cmwaijozh00gg01pg5vz62wuy	cmwaijq4o00gm01pgccclyon4	cmwaijoze00gd01pgl3zl1j13	RECEIPT	20	Purchase order #1 received	cmwaijqdv00gq01pglav38ny5	2026-11-10 09:54:20.545
cmwaijque00h001pgtuo8txw4	cmwaijozf00ge01pgp6xsvv6u	cmwaijozh00gg01pg5vz62wuy	cmwaijq4o00gm01pgccclyon4	cmwaijoze00gd01pgl3zl1j13	SUPPLIER_RETURN	-1	Return to supplier for purchase order #1: E2E damaged supplier stock	cmwaijqub00gy01pgb4dxm5cu	2026-11-10 09:54:20.966
cmwaijrt600hc01pgysbv52dc	cmwaijozf00ge01pgp6xsvv6u	cmwaijozh00gg01pg5vz62wuy	cmwaijq4o00gm01pgccclyon4	cmwaijoze00gd01pgl3zl1j13	SALE	-2	POS sale #1	cmwaijrp900h801pgzu47dq0t	2026-11-10 09:54:22.218
\.


--
-- TOC entry 4259 (class 0 OID 25423)
-- Dependencies: 250
-- Data for Name: InventoryReservation; Type: TABLE DATA; Schema: public; Owner: saleserp_app
--

COPY public."InventoryReservation" (id, "organizationId", "storeId", "orderId", "variantId", quantity, "createdAt", "updatedAt") FROM stdin;
\.


--
-- TOC entry 4238 (class 0 OID 24751)
-- Dependencies: 229
-- Data for Name: Order; Type: TABLE DATA; Schema: public; Owner: saleserp_app
--

COPY public."Order" (id, "organizationId", "storeId", "customerId", "createdById", number, status, subtotal, "discountTotal", "taxTotal", total, currency, "createdAt", "updatedAt", "registerShiftId", "taxRate", notes, "promotionId", "promotionCode", "loyaltyPointsRedeemed", "loyaltyPointsEarned", "giftCardId", "giftCardRedeemed", "vatRate", "nhilRate", "getfundRate", "vatTotal", "nhilTotal", "getfundTotal", "taxComponentsRecorded") FROM stdin;
cmwahqag0000j01mk3gkr0el7	cmwahq7xb000701mkcfcdzwd8	cmwahq7xj000901mkz86uiqr5	\N	cmwahq7x1000601mkrnnbiopi	1	PAID	25.00	0.00	0.00	25.00	GHS	2026-11-10 09:31:26.688	2026-11-10 09:31:26.874	cmwahq9sh000h01mkpu3awe47	0.00	\N	\N	\N	0	0	\N	0.00	0.00	0.00	0.00	0.00	0.00	0.00	t
cmwahrf9s002e01mkt4wne150	cmwahrdgb002201mk0v5dwnm1	cmwahrdgd002401mkr3nmk74u	\N	cmwahrdg9002101mkeapg6xha	1	PAID	25.00	0.00	0.00	25.00	GHS	2026-11-10 09:32:19.6	2026-11-10 09:32:19.734	cmwahreyq002c01mk6q3pkeky	0.00	\N	\N	\N	0	0	\N	0.00	0.00	0.00	0.00	0.00	0.00	0.00	t
cmwahwnrf004901mkznupjm4d	cmwahwlgx003x01mkelb94jdu	cmwahwlh1003z01mk5k8szpbb	\N	cmwahwlgo003w01mkm1jx2z3b	1	PAID	25.00	0.00	0.00	25.00	GHS	2026-11-10 09:36:23.883	2026-11-10 09:36:24.055	cmwahwnbf004701mk8npbdivf	0.00	\N	\N	\N	0	0	\N	0.00	0.00	0.00	0.00	0.00	0.00	0.00	t
cmwahwqmr004t01mkkylnez2l	cmwahwoqy004h01mkosccptw3	cmwahwor0004j01mkmetx240m	\N	cmwahwoqx004g01mk927j3e0z	1	PAID	7.50	0.00	0.00	7.50	GHS	2026-11-10 09:36:27.603	2026-11-10 09:36:27.752	cmwahwq9o004r01mk2r01a2dh	0.00	\N	\N	\N	0	0	\N	0.00	0.00	0.00	0.00	0.00	0.00	0.00	t
cmwahxk4y006801mkwflc9raf	cmwahxgjq005e01mk1jh3ytrw	cmwahxgjt005g01mk2foi7l07	\N	cmwahxgjo005d01mkcqo1kgsh	1	PAID	25.00	0.00	0.00	25.00	GHS	2026-11-10 09:37:05.842	2026-11-10 09:37:06.017	cmwahxjla006601mk1cm76ev8	0.00	\N	\N	\N	0	0	\N	0.00	0.00	0.00	0.00	0.00	0.00	0.00	t
cmwaibi9w000d01pgdu09fwtc	cmwaibfot000101pgxf3f38z0	cmwaibfp1000301pgh7jnowg3	\N	cmwaibfon000001pggm05pspr	1	PAID	25.00	0.00	0.00	25.00	GHS	2026-11-10 09:47:56.612	2026-11-10 09:47:56.898	cmwaibhli000b01pg465cczzk	0.00	\N	\N	\N	0	0	\N	0.00	0.00	0.00	0.00	0.00	0.00	0.00	t
cmwaibl86000x01pg2af64awd	cmwaibjce000l01pg4sbb6oms	cmwaibjcj000n01pgmbf231cu	\N	cmwaibjcb000k01pgp9w783uc	1	PAID	7.50	0.00	0.00	7.50	GHS	2026-11-10 09:48:00.438	2026-11-10 09:48:00.575	cmwaibkt3000v01pgv4kh4kqw	0.00	\N	\N	\N	0	0	\N	0.00	0.00	0.00	0.00	0.00	0.00	0.00	t
cmwaibnsy001m01pgcki84lae	cmwaiblve001501pgbepc1136	cmwaiblvf001701pg6o5pqii3	\N	cmwaiblvd001401pgwto8faaw	1	PARTIALLY_REFUNDED	200.00	20.00	0.00	180.00	GHS	2026-11-10 09:48:03.778	2026-11-10 09:48:04.544	cmwaibngs001k01pgcurzuzpx	0.00	\N	cmwaibn2p001f01pgt3r0aq2s	E2E1794304080732RETAILDESKTOP	0	0	cmwaibnap001h01pgafbn9l7o	5.00	0.00	0.00	0.00	0.00	0.00	0.00	t
cmwaig4wp002n01pg57ilht0t	cmwaig35a002b01pgf3gtnedg	cmwaig35b002d01pgwo7pazh8	\N	cmwaig359002a01pgt2arwo9p	1	PAID	25.00	0.00	0.00	25.00	GHS	2026-11-10 09:51:32.569	2026-11-10 09:51:32.695	cmwaig4mj002l01pgw7pjqbrt	0.00	\N	\N	\N	0	0	\N	0.00	0.00	0.00	0.00	0.00	0.00	0.00	t
cmwaig7kk003701pgotdqyzm5	cmwaig5mp002v01pgxqnw6q8w	cmwaig5mq002x01pgpewvbitd	\N	cmwaig5mn002u01pg6zf6i1ej	1	PAID	7.50	0.00	0.00	7.50	GHS	2026-11-10 09:51:36.02	2026-11-10 09:51:36.424	cmwaig6s6003501pg2kjm0pus	0.00	\N	\N	\N	0	0	\N	0.00	0.00	0.00	0.00	0.00	0.00	0.00	t
cmwaigawh003w01pgbw8cfjs5	cmwaig8oo003f01pgv0mtrwwl	cmwaig8oq003h01pg52w7kv7t	\N	cmwaig8om003e01pguo7m647g	1	PARTIALLY_REFUNDED	200.00	20.00	0.00	180.00	GHS	2026-11-10 09:51:40.337	2026-11-10 09:51:41.094	cmwaigal0003u01pg7405ccd0	0.00	\N	cmwaiga81003p01pg7j6qp8kt	E2E1794304296645RETAILDESKTOP	0	0	cmwaigaf7003r01pgia9bhjir	5.00	0.00	0.00	0.00	0.00	0.00	0.00	t
cmwaigftb005901pgqhkjf15o	cmwaigc75004f01pg3es7l5jl	cmwaigc77004h01pg05lcbt7g	\N	cmwaigc75004e01pgbcnzn5hg	1	PAID	25.00	0.00	0.00	25.00	GHS	2026-11-10 09:51:46.703	2026-11-10 09:51:46.837	cmwaigfi6005701pgmhcsk30v	0.00	\N	\N	\N	0	0	\N	0.00	0.00	0.00	0.00	0.00	0.00	0.00	t
cmwaigsuq006501pg5s55sbfy	cmwaigr27005t01pgr1k4pu3r	cmwaigr28005v01pg3asfcepf	\N	cmwaigr26005s01pgashbo3u9	1	PAID	25.00	0.00	0.00	25.00	GHS	2026-11-10 09:52:03.602	2026-11-10 09:52:03.774	cmwaigsl0006301pgeieid8tw	0.00	\N	\N	\N	0	0	\N	0.00	0.00	0.00	0.00	0.00	0.00	0.00	t
cmwaigvre006p01pg6jr0x2f4	cmwaigtkk006d01pgpy03dx19	cmwaigtkl006f01pg8zzo0q04	\N	cmwaigtkj006c01pg58sv6ldj	1	PAID	7.50	0.00	0.00	7.50	GHS	2026-11-10 09:52:07.37	2026-11-10 09:52:07.585	cmwaigv6b006n01pg42p5xsks	0.00	\N	\N	\N	0	0	\N	0.00	0.00	0.00	0.00	0.00	0.00	0.00	t
cmwaigyw0007e01pggje0jfqt	cmwaigwjq006x01pg31heybci	cmwaigwjs006z01pghpv4rhtr	\N	cmwaigwjp006w01pg975n2vhw	1	PARTIALLY_REFUNDED	200.00	20.00	0.00	180.00	GHS	2026-11-10 09:52:11.424	2026-11-10 09:52:12.176	cmwaigyl4007c01pgjn862ob7	0.00	\N	cmwaigy4c007701pg19s5f4e6	E2E1794304327770RETAILMOBILE	0	0	cmwaigyc0007901pgap5gm4yi	5.00	0.00	0.00	0.00	0.00	0.00	0.00	t
cmwaih3k7008r01pgsvhl4naw	cmwaih06g007x01pgtkf9eupe	cmwaih06h007z01pgvrpcis48	\N	cmwaih06f007w01pgeobpuo9b	1	PAID	25.00	0.00	0.00	25.00	GHS	2026-11-10 09:52:17.479	2026-11-10 09:52:17.659	cmwaih32b008p01pg39nth6wa	0.00	\N	\N	\N	0	0	\N	0.00	0.00	0.00	0.00	0.00	0.00	0.00	t
cmwaiioji00ap01pg2q6nr17i	cmwaiimqw00ad01pg1n6dlk9s	cmwaiimqy00af01pg7i56f32l	\N	cmwaiimqv00ac01pgyget1wg9	1	PAID	25.00	0.00	0.00	25.00	GHS	2026-11-10 09:53:31.326	2026-11-10 09:53:31.485	cmwaiio8n00an01pgkjcbjpji	0.00	\N	\N	\N	0	0	\N	0.00	0.00	0.00	0.00	0.00	0.00	0.00	t
cmwaiir6m00b901pgmbs2wqxz	cmwaiip9r00ax01pg9jg9qxop	cmwaiip9t00az01pgd2aa0u01	\N	cmwaiip9q00aw01pghcj9zt31	1	PAID	7.50	0.00	0.00	7.50	GHS	2026-11-10 09:53:34.75	2026-11-10 09:53:34.949	cmwaiiqs300b701pgpdwqiopt	0.00	\N	\N	\N	0	0	\N	0.00	0.00	0.00	0.00	0.00	0.00	0.00	t
cmwaiiuma00by01pgdgc8r126	cmwaiisg700bh01pgby6qtij5	cmwaiisg900bj01pg1d4045iw	\N	cmwaiisg500bg01pgi1qtrtwt	1	PARTIALLY_REFUNDED	200.00	20.00	0.00	180.00	GHS	2026-11-10 09:53:39.202	2026-11-10 09:53:39.941	cmwaiiubt00bw01pgol29bbd7	0.00	\N	cmwaiituq00br01pgyrviwb0y	E2E1794304415087RETAILDESKTOP	0	0	cmwaiiu3200bt01pg1rannw8d	5.00	0.00	0.00	0.00	0.00	0.00	0.00	t
cmwaiiypd00db01pgm7gwrnma	cmwaiivw800ch01pg4pk3hhtp	cmwaiivwb00cj01pghjc96170	\N	cmwaiivw700cg01pgsiq6fmws	1	PAID	25.00	0.00	0.00	25.00	GHS	2026-11-10 09:53:44.497	2026-11-10 09:53:44.597	cmwaiiyf100d901pguac3ef01	0.00	\N	\N	\N	0	0	\N	0.00	0.00	0.00	0.00	0.00	0.00	0.00	t
cmwaijhky00em01pgvbw1qr7r	cmwaijg7600ea01pgxa6gtkxz	cmwaijg7800ec01pg19qomv9z	\N	cmwaijg7600e901pglm79xjh3	1	PAID	25.00	0.00	0.00	25.00	GHS	2026-11-10 09:54:08.962	2026-11-10 09:54:09.137	cmwaijhb300ek01pgmskf9bbr	0.00	\N	\N	\N	0	0	\N	0.00	0.00	0.00	0.00	0.00	0.00	0.00	t
cmwaijkmq00f601pgnt8sxacc	cmwaijiqo00eu01pg5eqghgte	cmwaijiqx00ew01pgkbovfnh7	\N	cmwaijiqi00et01pggdygfbi5	1	PAID	7.50	0.00	0.00	7.50	GHS	2026-11-10 09:54:12.914	2026-11-10 09:54:13.029	cmwaijk7u00f401pgyu4rqb3c	0.00	\N	\N	\N	0	0	\N	0.00	0.00	0.00	0.00	0.00	0.00	0.00	t
cmwaijnrr00fv01pgah32ivs1	cmwaijl6v00fe01pgzb587ypk	cmwaijl6w00fg01pgvmns9z98	\N	cmwaijl6u00fd01pg1p105tfj	1	PARTIALLY_REFUNDED	200.00	20.00	0.00	180.00	GHS	2026-11-10 09:54:16.983	2026-11-10 09:54:17.621	cmwaijnf700ft01pg0jawe6nu	0.00	\N	cmwaijmvc00fo01pgh0545fyw	E2E1794304453120RETAILMOBILE	0	0	cmwaijn5k00fq01pggbdv2cff	5.00	0.00	0.00	0.00	0.00	0.00	0.00	t
cmwaijrp900h801pgzu47dq0t	cmwaijozf00ge01pgp6xsvv6u	cmwaijozh00gg01pg5vz62wuy	\N	cmwaijoze00gd01pgl3zl1j13	1	PAID	25.00	0.00	0.00	25.00	GHS	2026-11-10 09:54:22.077	2026-11-10 09:54:22.221	cmwaijrgf00h601pgpfuxl5uz	0.00	\N	\N	\N	0	0	\N	0.00	0.00	0.00	0.00	0.00	0.00	0.00	t
\.


--
-- TOC entry 4239 (class 0 OID 24763)
-- Dependencies: 230
-- Data for Name: OrderItem; Type: TABLE DATA; Schema: public; Owner: saleserp_app
--

COPY public."OrderItem" (id, "orderId", "variantId", "productName", sku, quantity, "unitPrice", "lineTotal", "discountAmount", "taxAmount", "taxTreatment", "vatAmount", "nhilAmount", "getfundAmount") FROM stdin;
cmwahqag2000k01mkcuqnmoau	cmwahqag0000j01mk3gkr0el7	cmwahq9c3000d01mk6ny9xglp	E2E Soap	E2E-1794303081300-POS-DESKTOP	2	12.50	25.00	0.00	0.00	STANDARD	0.00	0.00	0.00
cmwahrf9t002f01mk42zbcjln	cmwahrf9s002e01mkt4wne150	cmwahrero002801mk7oud9p58	E2E Soap	E2E-1794303136295-POS-MOBILE	2	12.50	25.00	0.00	0.00	STANDARD	0.00	0.00	0.00
cmwahwnrh004a01mkl6arotgn	cmwahwnrf004901mkznupjm4d	cmwahwmwd004301mkl2zf0ul5	E2E Soap	E2E-1794303379078-POS-DESKTOP	2	12.50	25.00	0.00	0.00	STANDARD	0.00	0.00	0.00
cmwahwqmt004u01mkhs8uyih2	cmwahwqmr004t01mkkylnez2l	cmwahwq2a004n01mkvfyh3xgx	E2E Offline Cart	E2E-1794303384477-OFFLINE-DESKTOP	1	7.50	7.50	0.00	0.00	STANDARD	0.00	0.00	0.00
cmwahxk50006901mkrtouu6o9	cmwahxk4y006801mkwflc9raf	cmwahxhxn005m01mkxg8a9xx5	E2E Cola	E2E-1794303419701-BUY-DESKTOP	2	12.50	25.00	0.00	0.00	STANDARD	0.00	0.00	0.00
cmwaibi9z000e01pggav92b1e	cmwaibi9w000d01pgdu09fwtc	cmwaibh3l000701pg0afjmblg	E2E Soap	E2E-1794304071149-POS-DESKTOP	2	12.50	25.00	0.00	0.00	STANDARD	0.00	0.00	0.00
cmwaibl88000y01pgtoab9698	cmwaibl86000x01pg2af64awd	cmwaibkmi000r01pgspb4fcg7	E2E Offline Cart	E2E-1794304077271-OFFLINE-DESKTOP	1	7.50	7.50	0.00	0.00	STANDARD	0.00	0.00	0.00
cmwaibnsz001n01pgrsozecb8	cmwaibnsy001m01pgcki84lae	cmwaibmt9001b01pgnihq6w0e	E2E Gift Bundle	E2E-1794304080732-RETAIL-DESKTOP	2	100.00	180.00	20.00	0.00	STANDARD	0.00	0.00	0.00
cmwaig4wr002o01pgg1wr3468	cmwaig4wp002n01pg57ilht0t	cmwaig4ei002h01pgmwxyihe2	E2E Soap	E2E-1794304289482-POS-DESKTOP	2	12.50	25.00	0.00	0.00	STANDARD	0.00	0.00	0.00
cmwaig7ko003801pgzd20z8vn	cmwaig7kk003701pgotdqyzm5	cmwaig6kt003101pgmnkg6nzk	E2E Offline Cart	E2E-1794304292963-OFFLINE-DESKTOP	1	7.50	7.50	0.00	0.00	STANDARD	0.00	0.00	0.00
cmwaigawi003x01pg5eymhwok	cmwaigawh003w01pgbw8cfjs5	cmwaig9yl003l01pgneteyckm	E2E Gift Bundle	E2E-1794304296645-RETAIL-DESKTOP	2	100.00	180.00	20.00	0.00	STANDARD	0.00	0.00	0.00
cmwaigftd005a01pgnjzq044x	cmwaigftb005901pgqhkjf15o	cmwaigdf3004n01pg6p43okic	E2E Cola	E2E-1794304301483-BUY-DESKTOP	2	12.50	25.00	0.00	0.00	STANDARD	0.00	0.00	0.00
cmwaigsur006601pgpmbmulu8	cmwaigsuq006501pg5s55sbfy	cmwaigse2005z01pgfi953zzf	E2E Soap	E2E-1794304320709-POS-MOBILE	2	12.50	25.00	0.00	0.00	STANDARD	0.00	0.00	0.00
cmwaigvrf006q01pgmkhv3kob	cmwaigvre006p01pg6jr0x2f4	cmwaigupq006j01pgpc12wiiy	E2E Offline Cart	E2E-1794304324001-OFFLINE-MOBILE	1	7.50	7.50	0.00	0.00	STANDARD	0.00	0.00	0.00
cmwaigyw1007f01pgpyod2qbf	cmwaigyw0007e01pggje0jfqt	cmwaigxv9007301pg2hife6cx	E2E Gift Bundle	E2E-1794304327770-RETAIL-MOBILE	2	100.00	180.00	20.00	0.00	STANDARD	0.00	0.00	0.00
cmwaih3k9008s01pgt467od73	cmwaih3k7008r01pgsvhl4naw	cmwaih1ba008501pgl24frmfw	E2E Cola	E2E-1794304332563-BUY-MOBILE	2	12.50	25.00	0.00	0.00	STANDARD	0.00	0.00	0.00
cmwaiiojj00aq01pg5dfljvy3	cmwaiioji00ap01pg2q6nr17i	cmwaiio2200aj01pgw5hdlmj5	E2E Soap	E2E-1794304408459-POS-DESKTOP	2	12.50	25.00	0.00	0.00	STANDARD	0.00	0.00	0.00
cmwaiir6n00ba01pgep5kfswy	cmwaiir6m00b901pgmbs2wqxz	cmwaiiqlb00b301pgc64hefi3	E2E Offline Cart	E2E-1794304411732-OFFLINE-DESKTOP	1	7.50	7.50	0.00	0.00	STANDARD	0.00	0.00	0.00
cmwaiiuma00bz01pg24k2q3nv	cmwaiiuma00by01pgdgc8r126	cmwaiitkh00bn01pg232r0mg7	E2E Gift Bundle	E2E-1794304415087-RETAIL-DESKTOP	2	100.00	180.00	20.00	0.00	STANDARD	0.00	0.00	0.00
cmwaiiype00dc01pg91u1e9ze	cmwaiiypd00db01pgm7gwrnma	cmwaiiwz300cp01pg7sfa3ylo	E2E Cola	E2E-1794304420307-BUY-DESKTOP	2	12.50	25.00	0.00	0.00	STANDARD	0.00	0.00	0.00
cmwaijhkz00en01pg3mhofu1i	cmwaijhky00em01pgvbw1qr7r	cmwaijh4500eg01pg877d8ld9	E2E Soap	E2E-1794304446574-POS-MOBILE	2	12.50	25.00	0.00	0.00	STANDARD	0.00	0.00	0.00
cmwaijkmr00f701pgsx5y5x90	cmwaijkmq00f601pgnt8sxacc	cmwaijjz500f001pg5x16fxeo	E2E Offline Cart	E2E-1794304449373-OFFLINE-MOBILE	1	7.50	7.50	0.00	0.00	STANDARD	0.00	0.00	0.00
cmwaijnrs00fw01pgog061bfr	cmwaijnrr00fv01pgah32ivs1	cmwaijmiw00fk01pg1xof4qqp	E2E Gift Bundle	E2E-1794304453120-RETAIL-MOBILE	2	100.00	180.00	20.00	0.00	STANDARD	0.00	0.00	0.00
cmwaijrpa00h901pgvbzmbaoq	cmwaijrp900h801pgzu47dq0t	cmwaijq4o00gm01pgccclyon4	E2E Cola	E2E-1794304458022-BUY-MOBILE	2	12.50	25.00	0.00	0.00	STANDARD	0.00	0.00	0.00
\.


--
-- TOC entry 4228 (class 0 OID 24661)
-- Dependencies: 219
-- Data for Name: Organization; Type: TABLE DATA; Schema: public; Owner: saleserp_app
--

COPY public."Organization" (id, name, slug, "countryCode", currency, timezone, "allowNegativeStock", "createdAt", "updatedAt", "taxRate") FROM stdin;
cmwafxmh9000101mkr77595vh	E2E Shop 1794300068577-desktop	e2e-shop-1794300068577-desktop-cb1ac070	GH	GHS	Africa/Accra	f	2026-11-10 08:41:09.645	2026-11-10 08:41:09.645	0.00
cmwahq7xb000701mkcfcdzwd8	E2E Shop 1794303081300-pos-desktop	e2e-shop-1794303081300-pos-desktop-c174f891	GH	GHS	Africa/Accra	f	2026-11-10 09:31:23.423	2026-11-10 09:31:23.423	0.00
cmwahqbdd000r01mkhhtzbprt	E2E Shop 1794303087244-offline-desktop	e2e-shop-1794303087244-offline-desktop-2926b9be	GH	GHS	Africa/Accra	f	2026-11-10 09:31:27.89	2026-11-10 09:31:27.89	0.00
cmwahqfss001401mkz6brfi77	E2E Shop 1794303092734-retail-desktop	e2e-shop-1794303092734-retail-desktop-d5664c46	GH	GHS	Africa/Accra	f	2026-11-10 09:31:33.628	2026-11-10 09:31:33.628	0.00
pg_dump: dumping contents of table "public.GiftCard"
pg_dump: processing data for table "public.GiftCardTransaction"
pg_dump: dumping contents of table "public.GiftCardTransaction"
pg_dump: processing data for table "public.InAppNotification"
pg_dump: dumping contents of table "public.InAppNotification"
pg_dump: processing data for table "public.InventoryLevel"
pg_dump: dumping contents of table "public.InventoryLevel"
pg_dump: processing data for table "public.InventoryMovement"
pg_dump: dumping contents of table "public.InventoryMovement"
pg_dump: processing data for table "public.InventoryReservation"
pg_dump: dumping contents of table "public.InventoryReservation"
pg_dump: processing data for table "public.Order"
pg_dump: dumping contents of table "public.Order"
pg_dump: processing data for table "public.OrderItem"
pg_dump: dumping contents of table "public.OrderItem"
pg_dump: processing data for table "public.Organization"
pg_dump: dumping contents of table "public.Organization"
pg_dump: processing data for table "public.OrganizationMembership"
pg_dump: dumping contents of table "public.OrganizationMembership"
pg_dump: processing data for table "public.OrganizationStoreAssignment"
pg_dump: dumping contents of table "public.OrganizationStoreAssignment"
cmwahr4s0001h01mkysk1g2tj	E2E Purchasing 1794303124580-buy-desktop	e2e-purchasing-1794303124580-buy-desktop-31636c9b	GH	GHS	Africa/Accra	f	2026-11-10 09:32:06	2026-11-10 09:32:06	0.00
cmwahrdgb002201mk0v5dwnm1	E2E Shop 1794303136295-pos-mobile	e2e-shop-1794303136295-pos-mobile-dc222ac8	GH	GHS	Africa/Accra	f	2026-11-10 09:32:17.243	2026-11-10 09:32:17.243	0.00
cmwahrfxv002m01mk8ckutzvx	E2E Shop 1794303139944-offline-mobile	e2e-shop-1794303139944-offline-mobile-b45a0772	GH	GHS	Africa/Accra	f	2026-11-10 09:32:20.467	2026-11-10 09:32:20.467	0.00
cmwahrjuu002z01mktakod19x	E2E Shop 1794303144044-retail-mobile	e2e-shop-1794303144044-retail-mobile-9df3d243	GH	GHS	Africa/Accra	f	2026-11-10 09:32:25.542	2026-11-10 09:32:25.542	0.00
cmwahs8au003c01mk3zdskrl9	E2E Purchasing 1794303175701-buy-mobile	e2e-purchasing-1794303175701-buy-mobile-d6e6c23b	GH	GHS	Africa/Accra	f	2026-11-10 09:32:57.222	2026-11-10 09:32:57.222	0.00
cmwahwlgx003x01mkelb94jdu	E2E Shop 1794303379078-pos-desktop	e2e-shop-1794303379078-pos-desktop-bc8a739f	GH	GHS	Africa/Accra	f	2026-11-10 09:36:20.913	2026-11-10 09:36:20.913	0.00
cmwahwoqy004h01mkosccptw3	E2E Shop 1794303384477-offline-desktop	e2e-shop-1794303384477-offline-desktop-fae226af	GH	GHS	Africa/Accra	f	2026-11-10 09:36:25.162	2026-11-10 09:36:25.162	0.00
cmwahwr8z005101mksvhxw7ha	E2E Shop 1794303387886-retail-desktop	e2e-shop-1794303387886-retail-desktop-93b3fae0	GH	GHS	Africa/Accra	f	2026-11-10 09:36:28.403	2026-11-10 09:36:28.403	0.00
cmwahxgjq005e01mk1jh3ytrw	E2E Purchasing 1794303419701-buy-desktop	e2e-purchasing-1794303419701-buy-desktop-f3dc0e0a	GH	GHS	Africa/Accra	f	2026-11-10 09:37:01.19	2026-11-10 09:37:01.19	0.00
cmwaibfot000101pgxf3f38z0	E2E Shop 1794304071149-pos-desktop	e2e-shop-1794304071149-pos-desktop-da45b343	GH	GHS	Africa/Accra	f	2026-11-10 09:47:53.261	2026-11-10 09:47:53.261	0.00
cmwaibjce000l01pg4sbb6oms	E2E Shop 1794304077271-offline-desktop	e2e-shop-1794304077271-offline-desktop-bde8116b	GH	GHS	Africa/Accra	f	2026-11-10 09:47:57.998	2026-11-10 09:47:57.998	0.00
cmwaiblve001501pgbepc1136	E2E Shop 1794304080732-retail-desktop	e2e-shop-1794304080732-retail-desktop-85f5aec2	GH	GHS	Africa/Accra	f	2026-11-10 09:48:01.274	2026-11-10 09:48:01.274	0.00
cmwaig0n0002501pgevg2ftuo	E2E Shop 1794304286492-desktop	e2e-shop-1794304286492-desktop-264d18bf	GH	GHS	Africa/Accra	f	2026-11-10 09:51:27.036	2026-11-10 09:51:27.036	0.00
cmwaig35a002b01pgf3gtnedg	E2E Shop 1794304289482-pos-desktop	e2e-shop-1794304289482-pos-desktop-d13ae6af	GH	GHS	Africa/Accra	f	2026-11-10 09:51:30.286	2026-11-10 09:51:30.286	0.00
cmwaig5mp002v01pgxqnw6q8w	E2E Shop 1794304292963-offline-desktop	e2e-shop-1794304292963-offline-desktop-fcd0c07b	GH	GHS	Africa/Accra	f	2026-11-10 09:51:33.505	2026-11-10 09:51:33.505	0.00
cmwaig8oo003f01pgv0mtrwwl	E2E Shop 1794304296645-retail-desktop	e2e-shop-1794304296645-retail-desktop-7c10ee8b	GH	GHS	Africa/Accra	f	2026-11-10 09:51:37.464	2026-11-10 09:51:37.464	0.00
cmwaigc75004f01pg3es7l5jl	E2E Purchasing 1794304301483-buy-desktop	e2e-purchasing-1794304301483-buy-desktop-c55b0bbb	GH	GHS	Africa/Accra	f	2026-11-10 09:51:42.017	2026-11-10 09:51:42.017	0.00
cmwaiggzq005h01pgea2id16m	E2E Smoke 1794304307255-smoke-desktop	e2e-smoke-1794304307255-smoke-desktop-29147251	GH	GHS	Africa/Accra	f	2026-11-10 09:51:48.231	2026-11-10 09:51:48.231	0.00
cmwaigp9j005n01pg632fuisl	E2E Shop 1794304317603-mobile	e2e-shop-1794304317603-mobile-c0c98cf5	GH	GHS	Africa/Accra	f	2026-11-10 09:51:58.951	2026-11-10 09:51:58.951	0.00
cmwaigr27005t01pgr1k4pu3r	E2E Shop 1794304320709-pos-mobile	e2e-shop-1794304320709-pos-mobile-d958464c	GH	GHS	Africa/Accra	f	2026-11-10 09:52:01.279	2026-11-10 09:52:01.279	0.00
cmwaigtkk006d01pgpy03dx19	E2E Shop 1794304324001-offline-mobile	e2e-shop-1794304324001-offline-mobile-189b9a60	GH	GHS	Africa/Accra	f	2026-11-10 09:52:04.532	2026-11-10 09:52:04.532	0.00
cmwaigwjq006x01pg31heybci	E2E Shop 1794304327770-retail-mobile	e2e-shop-1794304327770-retail-mobile-ba74e533	GH	GHS	Africa/Accra	f	2026-11-10 09:52:08.39	2026-11-10 09:52:08.39	0.00
cmwaih06g007x01pgtkf9eupe	E2E Purchasing 1794304332563-buy-mobile	e2e-purchasing-1794304332563-buy-mobile-1fabf586	GH	GHS	Africa/Accra	f	2026-11-10 09:52:13.096	2026-11-10 09:52:13.096	0.00
cmwaih4na008z01pgtj6ywcbb	E2E Smoke 1794304338226-smoke-mobile	e2e-smoke-1794304338226-smoke-mobile-9afd68ae	GH	GHS	Africa/Accra	f	2026-11-10 09:52:18.886	2026-11-10 09:52:18.886	0.00
cmwaii4vf009501pgysq18mah	E2E reset-desktop 1794304383668	e2e-reset-desktop-1794304383668-90aae5d5	GH	GHS	Africa/Accra	f	2026-11-10 09:53:05.836	2026-11-10 09:53:05.836	0.00
cmwaii8rt009b01pgpl4t7vwz	E2E invite-desktop 1794304383668	e2e-invite-desktop-1794304383668-c2024c53	GH	GHS	Africa/Accra	f	2026-11-10 09:53:10.889	2026-11-10 09:53:10.889	0.00
cmwaiie78009k01pgof758lx9	E2E Shop 1794304397363-desktop	e2e-shop-1794304397363-desktop-a86cc9d2	GH	GHS	Africa/Accra	f	2026-11-10 09:53:17.924	2026-11-10 09:53:17.924	0.00
cmwaiigf4009q01pg0ddqq9e9	E2E trial 1794304399727	e2e-trial-1794304399727-90afdecc	GH	GHS	Africa/Accra	f	2026-11-10 09:53:20.8	2026-11-10 09:53:20.8	0.00
cmwaiijkj00a001pg4hdol3ie	E2E paid 1794304399727	e2e-paid-1794304399727-8fdb40c6	GH	GHS	Africa/Accra	f	2026-11-10 09:53:24.883	2026-11-10 09:53:24.883	0.00
cmwaiimqw00ad01pg1n6dlk9s	E2E Shop 1794304408459-pos-desktop	e2e-shop-1794304408459-pos-desktop-10c52da4	GH	GHS	Africa/Accra	f	2026-11-10 09:53:29	2026-11-10 09:53:29	0.00
cmwaiip9r00ax01pg9jg9qxop	E2E Shop 1794304411732-offline-desktop	e2e-shop-1794304411732-offline-desktop-d3a48909	GH	GHS	Africa/Accra	f	2026-11-10 09:53:32.271	2026-11-10 09:53:32.271	0.00
cmwaiisg700bh01pgby6qtij5	E2E Shop 1794304415087-retail-desktop	e2e-shop-1794304415087-retail-desktop-7be977a9	GH	GHS	Africa/Accra	f	2026-11-10 09:53:36.391	2026-11-10 09:53:36.391	0.00
cmwaiivw800ch01pg4pk3hhtp	E2E Purchasing 1794304420307-buy-desktop	e2e-purchasing-1794304420307-buy-desktop-70403b3a	GH	GHS	Africa/Accra	f	2026-11-10 09:53:40.856	2026-11-10 09:53:40.856	0.00
cmwaiizuz00dj01pgk77t4oaa	E2E Smoke 1794304424971-smoke-desktop	e2e-smoke-1794304424971-smoke-desktop-9e7d7b8f	GH	GHS	Africa/Accra	f	2026-11-10 09:53:45.995	2026-11-10 09:53:45.995	0.00
cmwaij53600dp01pgmws0d5yr	E2E reset-mobile 1794304431145	e2e-reset-mobile-1794304431145-fb406e34	GH	GHS	Africa/Accra	f	2026-11-10 09:53:52.77	2026-11-10 09:53:52.77	0.00
cmwaij8kt00dv01pgmg2o0b2x	E2E invite-mobile 1794304431145	e2e-invite-mobile-1794304431145-cf029b68	GH	GHS	Africa/Accra	f	2026-11-10 09:53:57.293	2026-11-10 09:53:57.293	0.00
cmwaije9d00e401pgpw9xrvrm	E2E Shop 1794304443586-mobile	e2e-shop-1794304443586-mobile-e7ccab13	GH	GHS	Africa/Accra	f	2026-11-10 09:54:04.657	2026-11-10 09:54:04.657	0.00
cmwaijg7600ea01pgxa6gtkxz	E2E Shop 1794304446574-pos-mobile	e2e-shop-1794304446574-pos-mobile-bf0d32dd	GH	GHS	Africa/Accra	f	2026-11-10 09:54:07.17	2026-11-10 09:54:07.17	0.00
cmwaijiqo00eu01pg5eqghgte	E2E Shop 1794304449373-offline-mobile	e2e-shop-1794304449373-offline-mobile-df3b616b	GH	GHS	Africa/Accra	f	2026-11-10 09:54:10.464	2026-11-10 09:54:10.464	0.00
cmwaijl6v00fe01pgzb587ypk	E2E Shop 1794304453120-retail-mobile	e2e-shop-1794304453120-retail-mobile-eaafeecf	GH	GHS	Africa/Accra	f	2026-11-10 09:54:13.639	2026-11-10 09:54:13.639	0.00
cmwaijozf00ge01pgp6xsvv6u	E2E Purchasing 1794304458022-buy-mobile	e2e-purchasing-1794304458022-buy-mobile-e0ecddc3	GH	GHS	Africa/Accra	f	2026-11-10 09:54:18.555	2026-11-10 09:54:18.555	0.00
cmwaijt0b00hg01pg6knjdy1f	E2E Smoke 1794304462590-smoke-mobile	e2e-smoke-1794304462590-smoke-mobile-07311581	GH	GHS	Africa/Accra	f	2026-11-10 09:54:23.771	2026-11-10 09:54:23.771	0.00
\.


--
-- TOC entry 4230 (class 0 OID 24681)
-- Dependencies: 221
-- Data for Name: OrganizationMembership; Type: TABLE DATA; Schema: public; Owner: saleserp_app
--

COPY public."OrganizationMembership" (id, "organizationId", "userId", role, "createdAt") FROM stdin;
cmwafxmhf000201mkr1b1axgg	cmwafxmh9000101mkr77595vh	cmwafxmh3000001mkud36fsec	OWNER	2026-11-10 08:41:09.651
cmwahq7xe000801mk0fwsxd0n	cmwahq7xb000701mkcfcdzwd8	cmwahq7x1000601mkrnnbiopi	OWNER	2026-11-10 09:31:23.427
cmwahqbde000s01mkurh3kxxi	cmwahqbdd000r01mkhhtzbprt	cmwahqbdc000q01mkwmkux8uf	OWNER	2026-11-10 09:31:27.89
cmwahqfst001501mk3t6m3lzg	cmwahqfss001401mkz6brfi77	cmwahqfsr001301mk4m1ybsl1	OWNER	2026-11-10 09:31:33.629
cmwahr4s1001i01mkikjklzx7	cmwahr4s0001h01mkysk1g2tj	cmwahr4rx001g01mky6l3xekq	OWNER	2026-11-10 09:32:06.001
cmwahrdgc002301mk0gnawcmu	cmwahrdgb002201mk0v5dwnm1	cmwahrdg9002101mkeapg6xha	OWNER	2026-11-10 09:32:17.244
cmwahrfxw002n01mkxg22nf00	cmwahrfxv002m01mk8ckutzvx	cmwahrfxu002l01mk0wtk9j4g	OWNER	2026-11-10 09:32:20.468
cmwahrjuw003001mk12ytqldm	cmwahrjuu002z01mktakod19x	cmwahrjus002y01mkaona9cfq	OWNER	2026-11-10 09:32:25.544
cmwahs8aw003d01mkvfi8dns1	cmwahs8au003c01mk3zdskrl9	cmwahs8ar003b01mk1kxlbf91	OWNER	2026-11-10 09:32:57.224
cmwahwlgy003y01mk0lrcikz3	cmwahwlgx003x01mkelb94jdu	cmwahwlgo003w01mkm1jx2z3b	OWNER	2026-11-10 09:36:20.914
cmwahwoqz004i01mk4mjcthkt	cmwahwoqy004h01mkosccptw3	cmwahwoqx004g01mk927j3e0z	OWNER	2026-11-10 09:36:25.163
cmwahwr90005201mkoo8by1le	cmwahwr8z005101mksvhxw7ha	cmwahwr8y005001mk881edqoj	OWNER	2026-11-10 09:36:28.404
cmwahxgjr005f01mkqxkjn7ow	cmwahxgjq005e01mk1jh3ytrw	cmwahxgjo005d01mkcqo1kgsh	OWNER	2026-11-10 09:37:01.191
cmwaibfox000201pgb4ve33hm	cmwaibfot000101pgxf3f38z0	cmwaibfon000001pggm05pspr	OWNER	2026-11-10 09:47:53.265
cmwaibjch000m01pg13f1s25e	cmwaibjce000l01pg4sbb6oms	cmwaibjcb000k01pgp9w783uc	OWNER	2026-11-10 09:47:58.001
cmwaiblvf001601pgalf5lr0v	cmwaiblve001501pgbepc1136	cmwaiblvd001401pgwto8faaw	OWNER	2026-11-10 09:48:01.275
cmwaig0n1002601pgl7q08zns	cmwaig0n0002501pgevg2ftuo	cmwaig0mz002401pgratae0tt	OWNER	2026-11-10 09:51:27.037
cmwaig35a002c01pg1lkmejup	cmwaig35a002b01pgf3gtnedg	cmwaig359002a01pgt2arwo9p	OWNER	2026-11-10 09:51:30.287
cmwaig5mp002w01pg51nxvvn4	cmwaig5mp002v01pgxqnw6q8w	cmwaig5mn002u01pg6zf6i1ej	OWNER	2026-11-10 09:51:33.505
cmwaig8op003g01pgd24rmy1p	cmwaig8oo003f01pgv0mtrwwl	cmwaig8om003e01pguo7m647g	OWNER	2026-11-10 09:51:37.466
cmwaigc76004g01pg0hhdscyg	cmwaigc75004f01pg3es7l5jl	cmwaigc75004e01pgbcnzn5hg	OWNER	2026-11-10 09:51:42.018
cmwaiggzs005i01pgd7d8k1d3	cmwaiggzq005h01pgea2id16m	cmwaiggzp005g01pg93k2qd59	OWNER	2026-11-10 09:51:48.232
cmwaigp9l005o01pg8pusblcx	cmwaigp9j005n01pg632fuisl	cmwaigp9h005m01pgtgz4jssm	OWNER	2026-11-10 09:51:58.953
cmwaigr27005u01pgjbrks7gr	cmwaigr27005t01pgr1k4pu3r	cmwaigr26005s01pgashbo3u9	OWNER	2026-11-10 09:52:01.279
cmwaigtkl006e01pgwcp2b2rp	cmwaigtkk006d01pgpy03dx19	cmwaigtkj006c01pg58sv6ldj	OWNER	2026-11-10 09:52:04.533
cmwaigwjr006y01pgaia9oeh6	cmwaigwjq006x01pg31heybci	cmwaigwjp006w01pg975n2vhw	OWNER	2026-11-10 09:52:08.391
cmwaih06h007y01pge0gl4tvw	cmwaih06g007x01pgtkf9eupe	cmwaih06f007w01pgeobpuo9b	OWNER	2026-11-10 09:52:13.097
cmwaih4nb009001pgpn6z7gbr	cmwaih4na008z01pgtj6ywcbb	cmwaih4n9008y01pgja1k4yqr	OWNER	2026-11-10 09:52:18.887
cmwaii4vm009601pgws65fjno	cmwaii4vf009501pgysq18mah	cmwaii4v6009401pg1oyuo48i	OWNER	2026-11-10 09:53:05.842
cmwaii8rt009c01pgutv8tmuw	cmwaii8rt009b01pgpl4t7vwz	cmwaii8rs009a01pg738okhyp	OWNER	2026-11-10 09:53:10.889
cmwaii9ir009h01pgsb4l40w2	cmwaii8rt009b01pgpl4t7vwz	cmwaii9iq009g01pgnigl2hpo	CASHIER	2026-11-10 09:53:11.859
cmwaiie79009l01pgfz53zjc3	cmwaiie78009k01pgof758lx9	cmwaiie78009j01pg9tv8e0aj	OWNER	2026-11-10 09:53:17.925
cmwaiigf6009r01pgf82obnwj	cmwaiigf4009q01pg0ddqq9e9	cmwaiigf2009p01pgqifok7eg	OWNER	2026-11-10 09:53:20.802
cmwaiijkk00a101pgmauhriu9	cmwaiijkj00a001pg4hdol3ie	cmwaiijki009z01pgkt6iaqfc	OWNER	2026-11-10 09:53:24.884
cmwaiimqx00ae01pg9xlbsajm	cmwaiimqw00ad01pg1n6dlk9s	cmwaiimqv00ac01pgyget1wg9	OWNER	2026-11-10 09:53:29.001
cmwaiip9s00ay01pgxiwzeamj	cmwaiip9r00ax01pg9jg9qxop	cmwaiip9q00aw01pghcj9zt31	OWNER	2026-11-10 09:53:32.272
cmwaiisg800bi01pgnxgqi3mx	cmwaiisg700bh01pgby6qtij5	cmwaiisg500bg01pgi1qtrtwt	OWNER	2026-11-10 09:53:36.392
cmwaiivw800ci01pg3woj344g	cmwaiivw800ch01pg4pk3hhtp	cmwaiivw700cg01pgsiq6fmws	OWNER	2026-11-10 09:53:40.856
cmwaiizv000dk01pggiqdfvfg	cmwaiizuz00dj01pgk77t4oaa	cmwaiizux00di01pgspz0lfb1	OWNER	2026-11-10 09:53:45.996
cmwaij53800dq01pgrbykhph0	cmwaij53600dp01pgmws0d5yr	cmwaij53400do01pgdm8wieow	OWNER	2026-11-10 09:53:52.772
cmwaij8kt00dw01pgfqfmxn7e	cmwaij8kt00dv01pgmg2o0b2x	cmwaij8ks00du01pgrokqjgq9	OWNER	2026-11-10 09:53:57.293
cmwaij9bb00e101pgdfrb2z7n	cmwaij8kt00dv01pgmg2o0b2x	cmwaij9ba00e001pgjjmys2vq	CASHIER	2026-11-10 09:53:58.247
cmwaije9e00e501pgau4nasmr	cmwaije9d00e401pgpw9xrvrm	cmwaije9c00e301pgxkh1usbr	OWNER	2026-11-10 09:54:04.658
cmwaijg7700eb01pgnqma0w59	cmwaijg7600ea01pgxa6gtkxz	cmwaijg7600e901pglm79xjh3	OWNER	2026-11-10 09:54:07.171
cmwaijiqs00ev01pgl5ymwz7a	cmwaijiqo00eu01pg5eqghgte	cmwaijiqi00et01pggdygfbi5	OWNER	2026-11-10 09:54:10.468
cmwaijl6v00ff01pgdttedaxt	cmwaijl6v00fe01pgzb587ypk	cmwaijl6u00fd01pg1p105tfj	OWNER	2026-11-10 09:54:13.639
cmwaijozg00gf01pgs61u7mcf	cmwaijozf00ge01pgp6xsvv6u	cmwaijoze00gd01pgl3zl1j13	OWNER	2026-11-10 09:54:18.556
cmwaijt0c00hh01pgjrhmkaj7	cmwaijt0b00hg01pg6knjdy1f	cmwaijt0a00hf01pgeg5boofs	OWNER	2026-11-10 09:54:23.772
\.


--
-- TOC entry 4258 (class 0 OID 25402)
-- Dependencies: 249
-- Data for Name: OrganizationStoreAssignment; Type: TABLE DATA; Schema: public; Owner: saleserp_app
--

COPY public."OrganizationStoreAssignment" ("organizationId", "membershipId", "storeId", "createdAt") FROM stdin;
cmwaii8rt009b01pgpl4t7vwz	cmwaii9ir009h01pgsb4l40w2	cmwaii8rv009d01pg1j3r4mib	2026-11-10 09:53:11.861
cmwaij8kt00dv01pgmg2o0b2x	cmwaij9bb00e101pgdfrb2z7n	cmwaij8kv00dx01pgwx4dkp6v	2026-11-10 09:53:58.248
\.


--
-- TOC entry 4278 (class 0 OID 25949)
-- Dependencies: 269
-- Data for Name: OrganizationSubscription; Type: TABLE DATA; Schema: public; Owner: saleserp_app
--

COPY public."OrganizationSubscription" ("organizationId", kind, "expiresAt", "packageId") FROM stdin;
\.


--
-- TOC entry 4240 (class 0 OID 24770)
-- Dependencies: 231
-- Data for Name: Payment; Type: TABLE DATA; Schema: public; Owner: saleserp_app
--

COPY public."Payment" (id, "orderId", method, status, amount, provider, "providerRef", "idempotencyKey", "createdAt", "updatedAt", "cashReceived", "changeGiven") FROM stdin;
cmwahqal1000o01mkxmw4mvmu	cmwahqag0000j01mk3gkr0el7	CASH	SUCCEEDED	25.00	cash	cash-order:cmwahqag0000j01mk3gkr0el7	cash-order:cmwahqag0000j01mk3gkr0el7	2026-11-10 09:31:26.869	2026-11-10 09:31:26.869	25.00	0.00
cmwahrfdg002j01mkr6g68jrl	cmwahrf9s002e01mkt4wne150	CASH	SUCCEEDED	25.00	cash	cash-order:cmwahrf9s002e01mkt4wne150	cash-order:cmwahrf9s002e01mkt4wne150	2026-11-10 09:32:19.732	2026-11-10 09:32:19.732	25.00	0.00
cmwahwnw5004e01mk17zqs787	cmwahwnrf004901mkznupjm4d	CASH	SUCCEEDED	25.00	cash	cash-order:cmwahwnrf004901mkznupjm4d	cash-order:cmwahwnrf004901mkznupjm4d	2026-11-10 09:36:24.053	2026-11-10 09:36:24.053	25.00	0.00
cmwahwqqw004y01mkc1mymys0	cmwahwqmr004t01mkkylnez2l	CASH	SUCCEEDED	7.50	cash	cash-order:cmwahwqmr004t01mkkylnez2l	cash-order:cmwahwqmr004t01mkkylnez2l	2026-11-10 09:36:27.752	2026-11-10 09:36:27.752	7.50	0.00
cmwahxk9r006d01mk3b2frj3u	cmwahxk4y006801mkwflc9raf	CASH	SUCCEEDED	25.00	cash	cash-order:cmwahxk4y006801mkwflc9raf	cash-order:cmwahxk4y006801mkwflc9raf	2026-11-10 09:37:06.015	2026-11-10 09:37:06.015	25.00	0.00
cmwaibihp000i01pg0ji9ilnv	cmwaibi9w000d01pgdu09fwtc	CASH	SUCCEEDED	25.00	cash	cash-order:cmwaibi9w000d01pgdu09fwtc	cash-order:cmwaibi9w000d01pgdu09fwtc	2026-11-10 09:47:56.893	2026-11-10 09:47:56.893	25.00	0.00
cmwaiblby001201pgxn1g8s25	cmwaibl86000x01pg2af64awd	CASH	SUCCEEDED	7.50	cash	cash-order:cmwaibl86000x01pg2af64awd	cash-order:cmwaibl86000x01pg2af64awd	2026-11-10 09:48:00.574	2026-11-10 09:48:00.574	7.50	0.00
cmwaibnwj001s01pgggrsnw3v	cmwaibnsy001m01pgcki84lae	GIFT_CARD	PARTIALLY_REFUNDED	5.00	stored-value-gift-card	cmwaibnap001h01pgafbn9l7o	gift-card-order:cmwaibnsy001m01pgcki84lae	2026-11-10 09:48:03.907	2026-11-10 09:48:04.544	\N	\N
cmwaibnwk001t01pgsfgoz0o5	cmwaibnsy001m01pgcki84lae	CASH	PARTIALLY_REFUNDED	175.00	cash	cash-order:cmwaibnsy001m01pgcki84lae	cash-order:cmwaibnsy001m01pgcki84lae	2026-11-10 09:48:03.908	2026-11-10 09:48:04.544	175.00	0.00
cmwaig505002s01pgbjqxkcf3	cmwaig4wp002n01pg57ilht0t	CASH	SUCCEEDED	25.00	cash	cash-order:cmwaig4wp002n01pg57ilht0t	cash-order:cmwaig4wp002n01pg57ilht0t	2026-11-10 09:51:32.693	2026-11-10 09:51:32.693	25.00	0.00
cmwaig7vp003c01pgk4y8yjlq	cmwaig7kk003701pgotdqyzm5	CASH	SUCCEEDED	7.50	cash	cash-order:cmwaig7kk003701pgotdqyzm5	cash-order:cmwaig7kk003701pgotdqyzm5	2026-11-10 09:51:36.421	2026-11-10 09:51:36.421	7.50	0.00
cmwaigb08004201pg7l2yhvlq	cmwaigawh003w01pgbw8cfjs5	GIFT_CARD	PARTIALLY_REFUNDED	5.00	stored-value-gift-card	cmwaigaf7003r01pgia9bhjir	gift-card-order:cmwaigawh003w01pgbw8cfjs5	2026-11-10 09:51:40.472	2026-11-10 09:51:41.093	\N	\N
cmwaigb09004301pg90ld1doo	cmwaigawh003w01pgbw8cfjs5	CASH	PARTIALLY_REFUNDED	175.00	cash	cash-order:cmwaigawh003w01pgbw8cfjs5	cash-order:cmwaigawh003w01pgbw8cfjs5	2026-11-10 09:51:40.473	2026-11-10 09:51:41.093	175.00	0.00
pg_dump: processing data for table "public.OrganizationSubscription"
pg_dump: dumping contents of table "public.OrganizationSubscription"
pg_dump: processing data for table "public.Payment"
pg_dump: dumping contents of table "public.Payment"
pg_dump: processing data for table "public.PlatformAdmin"
pg_dump: dumping contents of table "public.PlatformAdmin"
pg_dump: processing data for table "public.PlatformAuditEvent"
pg_dump: dumping contents of table "public.PlatformAuditEvent"
pg_dump: processing data for table "public.PosRegister"
pg_dump: dumping contents of table "public.PosRegister"
pg_dump: processing data for table "public.PosRegisterAssignment"
pg_dump: dumping contents of table "public.PosRegisterAssignment"
pg_dump: processing data for table "public.Product"
pg_dump: dumping contents of table "public.Product"
pg_dump: processing data for table "public.ProductOption"
pg_dump: dumping contents of table "public.ProductOption"
cmwaigfx0005e01pgsk1tkufh	cmwaigftb005901pgqhkjf15o	CASH	SUCCEEDED	25.00	cash	cash-order:cmwaigftb005901pgqhkjf15o	cash-order:cmwaigftb005901pgqhkjf15o	2026-11-10 09:51:46.836	2026-11-10 09:51:46.836	25.00	0.00
cmwaigszh006a01pgy27h8ksv	cmwaigsuq006501pg5s55sbfy	CASH	SUCCEEDED	25.00	cash	cash-order:cmwaigsuq006501pg5s55sbfy	cash-order:cmwaigsuq006501pg5s55sbfy	2026-11-10 09:52:03.773	2026-11-10 09:52:03.773	25.00	0.00
cmwaigvxc006u01pg6sz9nono	cmwaigvre006p01pg6jr0x2f4	CASH	SUCCEEDED	7.50	cash	cash-order:cmwaigvre006p01pg6jr0x2f4	cash-order:cmwaigvre006p01pg6jr0x2f4	2026-11-10 09:52:07.584	2026-11-10 09:52:07.584	7.50	0.00
cmwaigz1o007k01pgj3l92qjm	cmwaigyw0007e01pggje0jfqt	GIFT_CARD	PARTIALLY_REFUNDED	5.00	stored-value-gift-card	cmwaigyc0007901pgap5gm4yi	gift-card-order:cmwaigyw0007e01pggje0jfqt	2026-11-10 09:52:11.628	2026-11-10 09:52:12.175	\N	\N
cmwaigz1o007l01pg5igm2czl	cmwaigyw0007e01pggje0jfqt	CASH	PARTIALLY_REFUNDED	175.00	cash	cash-order:cmwaigyw0007e01pggje0jfqt	cash-order:cmwaigyw0007e01pggje0jfqt	2026-11-10 09:52:11.628	2026-11-10 09:52:12.175	175.00	0.00
cmwaih3p5008w01pg2jogbzn7	cmwaih3k7008r01pgsvhl4naw	CASH	SUCCEEDED	25.00	cash	cash-order:cmwaih3k7008r01pgsvhl4naw	cash-order:cmwaih3k7008r01pgsvhl4naw	2026-11-10 09:52:17.657	2026-11-10 09:52:17.657	25.00	0.00
cmwaiionw00au01pgw1xcd45m	cmwaiioji00ap01pg2q6nr17i	CASH	SUCCEEDED	25.00	cash	cash-order:cmwaiioji00ap01pg2q6nr17i	cash-order:cmwaiioji00ap01pg2q6nr17i	2026-11-10 09:53:31.484	2026-11-10 09:53:31.484	25.00	0.00
cmwaiirc300be01pgxasnbgq9	cmwaiir6m00b901pgmbs2wqxz	CASH	SUCCEEDED	7.50	cash	cash-order:cmwaiir6m00b901pgmbs2wqxz	cash-order:cmwaiir6m00b901pgmbs2wqxz	2026-11-10 09:53:34.947	2026-11-10 09:53:34.947	7.50	0.00
cmwaiiuqg00c401pg4p2f6v5p	cmwaiiuma00by01pgdgc8r126	GIFT_CARD	PARTIALLY_REFUNDED	5.00	stored-value-gift-card	cmwaiiu3200bt01pg1rannw8d	gift-card-order:cmwaiiuma00by01pgdgc8r126	2026-11-10 09:53:39.352	2026-11-10 09:53:39.94	\N	\N
cmwaiiuqh00c501pg2danr30l	cmwaiiuma00by01pgdgc8r126	CASH	PARTIALLY_REFUNDED	175.00	cash	cash-order:cmwaiiuma00by01pgdgc8r126	cash-order:cmwaiiuma00by01pgdgc8r126	2026-11-10 09:53:39.353	2026-11-10 09:53:39.94	175.00	0.00
cmwaiiys400dg01pgeppz03dw	cmwaiiypd00db01pgm7gwrnma	CASH	SUCCEEDED	25.00	cash	cash-order:cmwaiiypd00db01pgm7gwrnma	cash-order:cmwaiiypd00db01pgm7gwrnma	2026-11-10 09:53:44.596	2026-11-10 09:53:44.596	25.00	0.00
cmwaijhps00er01pg0yizsujy	cmwaijhky00em01pgvbw1qr7r	CASH	SUCCEEDED	25.00	cash	cash-order:cmwaijhky00em01pgvbw1qr7r	cash-order:cmwaijhky00em01pgvbw1qr7r	2026-11-10 09:54:09.136	2026-11-10 09:54:09.136	25.00	0.00
cmwaijkpw00fb01pgv2z9joj0	cmwaijkmq00f601pgnt8sxacc	CASH	SUCCEEDED	7.50	cash	cash-order:cmwaijkmq00f601pgnt8sxacc	cash-order:cmwaijkmq00f601pgnt8sxacc	2026-11-10 09:54:13.028	2026-11-10 09:54:13.028	7.50	0.00
cmwaijnv900g101pgcz1gj37q	cmwaijnrr00fv01pgah32ivs1	GIFT_CARD	PARTIALLY_REFUNDED	5.00	stored-value-gift-card	cmwaijn5k00fq01pggbdv2cff	gift-card-order:cmwaijnrr00fv01pgah32ivs1	2026-11-10 09:54:17.109	2026-11-10 09:54:17.621	\N	\N
cmwaijnva00g201pgfw2eui6g	cmwaijnrr00fv01pgah32ivs1	CASH	PARTIALLY_REFUNDED	175.00	cash	cash-order:cmwaijnrr00fv01pgah32ivs1	cash-order:cmwaijnrr00fv01pgah32ivs1	2026-11-10 09:54:17.11	2026-11-10 09:54:17.621	175.00	0.00
cmwaijrt800hd01pg4lh7z4l6	cmwaijrp900h801pgzu47dq0t	CASH	SUCCEEDED	25.00	cash	cash-order:cmwaijrp900h801pgzu47dq0t	cash-order:cmwaijrp900h801pgzu47dq0t	2026-11-10 09:54:22.22	2026-11-10 09:54:22.22	25.00	0.00
\.


--
-- TOC entry 4274 (class 0 OID 25866)
-- Dependencies: 265
-- Data for Name: PlatformAdmin; Type: TABLE DATA; Schema: public; Owner: saleserp_app
--

COPY public."PlatformAdmin" ("userId", "createdAt") FROM stdin;
\.


--
-- TOC entry 4275 (class 0 OID 25874)
-- Dependencies: 266
-- Data for Name: PlatformAuditEvent; Type: TABLE DATA; Schema: public; Owner: saleserp_app
--

COPY public."PlatformAuditEvent" (id, "actorId", "organizationId", action, "createdAt", details) FROM stdin;
\.


--
-- TOC entry 4260 (class 0 OID 25448)
-- Dependencies: 251
-- Data for Name: PosRegister; Type: TABLE DATA; Schema: public; Owner: saleserp_app
--

COPY public."PosRegister" (id, "organizationId", "storeId", name, code, active, "createdAt", "updatedAt") FROM stdin;
cmwafxmhn000401mkmicmkmtb	cmwafxmh9000101mkr77595vh	cmwafxmhj000301mkwkaewtob	Main register	MAIN	t	2026-11-10 08:41:09.659	2026-11-10 08:41:09.659
cmwahq7xl000a01mkts36koo4	cmwahq7xb000701mkcfcdzwd8	cmwahq7xj000901mkz86uiqr5	Main register	MAIN	t	2026-11-10 09:31:23.434	2026-11-10 09:31:23.434
cmwahqbdg000u01mksa2o0l4b	cmwahqbdd000r01mkhhtzbprt	cmwahqbdf000t01mkwfx3mvy9	Main register	MAIN	t	2026-11-10 09:31:27.892	2026-11-10 09:31:27.892
cmwahqfsu001701mkepgn9tpb	cmwahqfss001401mkz6brfi77	cmwahqfst001601mksa4f98lc	Main register	MAIN	t	2026-11-10 09:31:33.63	2026-11-10 09:31:33.63
cmwahr4s4001k01mku2okwf7t	cmwahr4s0001h01mkysk1g2tj	cmwahr4s2001j01mkw0h53qo7	Main register	MAIN	t	2026-11-10 09:32:06.004	2026-11-10 09:32:06.004
cmwahrdgf002501mk1ru6mbof	cmwahrdgb002201mk0v5dwnm1	cmwahrdgd002401mkr3nmk74u	Main register	MAIN	t	2026-11-10 09:32:17.247	2026-11-10 09:32:17.247
cmwahrfxx002p01mk6t9ves4q	cmwahrfxv002m01mk8ckutzvx	cmwahrfxx002o01mkidqaft0w	Main register	MAIN	t	2026-11-10 09:32:20.469	2026-11-10 09:32:20.469
cmwahrjuz003201mkgfq0nqep	cmwahrjuu002z01mktakod19x	cmwahrjux003101mk568coob7	Main register	MAIN	t	2026-11-10 09:32:25.547	2026-11-10 09:32:25.547
cmwahs8az003f01mks4946p9q	cmwahs8au003c01mk3zdskrl9	cmwahs8ay003e01mk81y69crt	Main register	MAIN	t	2026-11-10 09:32:57.227	2026-11-10 09:32:57.227
cmwahwlh4004001mkkjzdfanh	cmwahwlgx003x01mkelb94jdu	cmwahwlh1003z01mk5k8szpbb	Main register	MAIN	t	2026-11-10 09:36:20.92	2026-11-10 09:36:20.92
cmwahwor1004k01mkh3d5rtmp	cmwahwoqy004h01mkosccptw3	cmwahwor0004j01mkmetx240m	Main register	MAIN	t	2026-11-10 09:36:25.165	2026-11-10 09:36:25.165
cmwahwr91005401mklx0lqdeu	cmwahwr8z005101mksvhxw7ha	cmwahwr91005301mk3rn80y98	Main register	MAIN	t	2026-11-10 09:36:28.406	2026-11-10 09:36:28.406
cmwahxgjv005h01mkjnzlw31i	cmwahxgjq005e01mk1jh3ytrw	cmwahxgjt005g01mk2foi7l07	Main register	MAIN	t	2026-11-10 09:37:01.195	2026-11-10 09:37:01.195
cmwaibfp4000401pgpniig437	cmwaibfot000101pgxf3f38z0	cmwaibfp1000301pgh7jnowg3	Main register	MAIN	t	2026-11-10 09:47:53.272	2026-11-10 09:47:53.272
cmwaibjcl000o01pglqkdepq5	cmwaibjce000l01pg4sbb6oms	cmwaibjcj000n01pgmbf231cu	Main register	MAIN	t	2026-11-10 09:47:58.005	2026-11-10 09:47:58.005
cmwaiblvg001801pgs18n44e3	cmwaiblve001501pgbepc1136	cmwaiblvf001701pg6o5pqii3	Main register	MAIN	t	2026-11-10 09:48:01.276	2026-11-10 09:48:01.276
cmwaig0n3002801pgfknz3naw	cmwaig0n0002501pgevg2ftuo	cmwaig0n2002701pgw6rikbae	Main register	MAIN	t	2026-11-10 09:51:27.039	2026-11-10 09:51:27.039
cmwaig35c002e01pgkrevlc5q	cmwaig35a002b01pgf3gtnedg	cmwaig35b002d01pgwo7pazh8	Main register	MAIN	t	2026-11-10 09:51:30.288	2026-11-10 09:51:30.288
cmwaig5mr002y01pgjx7v80fm	cmwaig5mp002v01pgxqnw6q8w	cmwaig5mq002x01pgpewvbitd	Main register	MAIN	t	2026-11-10 09:51:33.507	2026-11-10 09:51:33.507
cmwaig8or003i01pg7hba88zb	cmwaig8oo003f01pgv0mtrwwl	cmwaig8oq003h01pg52w7kv7t	Main register	MAIN	t	2026-11-10 09:51:37.467	2026-11-10 09:51:37.467
cmwaigc78004i01pgfr9lxon7	cmwaigc75004f01pg3es7l5jl	cmwaigc77004h01pg05lcbt7g	Main register	MAIN	t	2026-11-10 09:51:42.02	2026-11-10 09:51:42.02
cmwaiggzu005k01pggv6ldqgd	cmwaiggzq005h01pgea2id16m	cmwaiggzt005j01pge4bpthnd	Main register	MAIN	t	2026-11-10 09:51:48.234	2026-11-10 09:51:48.234
cmwaigp9n005q01pgcnncxirm	cmwaigp9j005n01pg632fuisl	cmwaigp9m005p01pg5fh5es3o	Main register	MAIN	t	2026-11-10 09:51:58.955	2026-11-10 09:51:58.955
cmwaigr29005w01pge2lkz2r9	cmwaigr27005t01pgr1k4pu3r	cmwaigr28005v01pg3asfcepf	Main register	MAIN	t	2026-11-10 09:52:01.281	2026-11-10 09:52:01.281
cmwaigtkm006g01pgojalnoom	cmwaigtkk006d01pgpy03dx19	cmwaigtkl006f01pg8zzo0q04	Main register	MAIN	t	2026-11-10 09:52:04.534	2026-11-10 09:52:04.534
cmwaigwjs007001pgc6fj3nsj	cmwaigwjq006x01pg31heybci	cmwaigwjs006z01pghpv4rhtr	Main register	MAIN	t	2026-11-10 09:52:08.392	2026-11-10 09:52:08.392
cmwaih06i008001pg7img1f6d	cmwaih06g007x01pgtkf9eupe	cmwaih06h007z01pgvrpcis48	Main register	MAIN	t	2026-11-10 09:52:13.098	2026-11-10 09:52:13.098
cmwaih4nd009201pgu1648g42	cmwaih4na008z01pgtj6ywcbb	cmwaih4nb009101pgqlblvox9	Main register	MAIN	t	2026-11-10 09:52:18.889	2026-11-10 09:52:18.889
cmwaii4w1009801pgc7uc82b4	cmwaii4vf009501pgysq18mah	cmwaii4vw009701pg0it0f8b9	Main register	MAIN	t	2026-11-10 09:53:05.857	2026-11-10 09:53:05.857
cmwaii8rx009e01pg2hn1us9y	cmwaii8rt009b01pgpl4t7vwz	cmwaii8rv009d01pg1j3r4mib	Main register	MAIN	t	2026-11-10 09:53:10.893	2026-11-10 09:53:10.893
cmwaiie7b009n01pgls8f75b5	cmwaiie78009k01pgof758lx9	cmwaiie7a009m01pgs4rncw81	Main register	MAIN	t	2026-11-10 09:53:17.927	2026-11-10 09:53:17.927
cmwaiigf9009t01pgbmqrzzxn	cmwaiigf4009q01pg0ddqq9e9	cmwaiigf7009s01pgk4k8vku0	Main register	MAIN	t	2026-11-10 09:53:20.805	2026-11-10 09:53:20.805
cmwaiijkl00a301pg65l5tzts	cmwaiijkj00a001pg4hdol3ie	cmwaiijkl00a201pglp2vpgya	Main register	MAIN	t	2026-11-10 09:53:24.885	2026-11-10 09:53:24.885
cmwaiimqy00ag01pgmoxoas0s	cmwaiimqw00ad01pg1n6dlk9s	cmwaiimqy00af01pg7i56f32l	Main register	MAIN	t	2026-11-10 09:53:29.002	2026-11-10 09:53:29.002
cmwaiip9t00b001pgggyhjblm	cmwaiip9r00ax01pg9jg9qxop	cmwaiip9t00az01pgd2aa0u01	Main register	MAIN	t	2026-11-10 09:53:32.274	2026-11-10 09:53:32.274
cmwaiisga00bk01pgwsqevxf8	cmwaiisg700bh01pgby6qtij5	cmwaiisg900bj01pg1d4045iw	Main register	MAIN	t	2026-11-10 09:53:36.394	2026-11-10 09:53:36.394
cmwaiivwb00ck01pghoz049di	cmwaiivw800ch01pg4pk3hhtp	cmwaiivwb00cj01pghjc96170	Main register	MAIN	t	2026-11-10 09:53:40.859	2026-11-10 09:53:40.859
cmwaiizv300dm01pg2zfw34ay	cmwaiizuz00dj01pgk77t4oaa	cmwaiizv200dl01pg3rldulh1	Main register	MAIN	t	2026-11-10 09:53:45.999	2026-11-10 09:53:45.999
cmwaij53b00ds01pg8momvz9b	cmwaij53600dp01pgmws0d5yr	cmwaij53a00dr01pgvb86xhp3	Main register	MAIN	t	2026-11-10 09:53:52.775	2026-11-10 09:53:52.775
cmwaij8kw00dy01pg07yc5ddu	cmwaij8kt00dv01pgmg2o0b2x	cmwaij8kv00dx01pgwx4dkp6v	Main register	MAIN	t	2026-11-10 09:53:57.296	2026-11-10 09:53:57.296
cmwaije9i00e701pgt1p1en2b	cmwaije9d00e401pgpw9xrvrm	cmwaije9f00e601pgcztymjio	Main register	MAIN	t	2026-11-10 09:54:04.662	2026-11-10 09:54:04.662
cmwaijg7800ed01pg6bu1c1jy	cmwaijg7600ea01pgxa6gtkxz	cmwaijg7800ec01pg19qomv9z	Main register	MAIN	t	2026-11-10 09:54:07.172	2026-11-10 09:54:07.172
cmwaijir100ex01pgd6k202th	cmwaijiqo00eu01pg5eqghgte	cmwaijiqx00ew01pgkbovfnh7	Main register	MAIN	t	2026-11-10 09:54:10.477	2026-11-10 09:54:10.477
cmwaijl6x00fh01pgmhnckjyf	cmwaijl6v00fe01pgzb587ypk	cmwaijl6w00fg01pgvmns9z98	Main register	MAIN	t	2026-11-10 09:54:13.641	2026-11-10 09:54:13.641
cmwaijozh00gh01pgsp9tniq2	cmwaijozf00ge01pgp6xsvv6u	cmwaijozh00gg01pg5vz62wuy	Main register	MAIN	t	2026-11-10 09:54:18.557	2026-11-10 09:54:18.557
cmwaijt0e00hj01pgaqwlzra3	cmwaijt0b00hg01pg6knjdy1f	cmwaijt0d00hi01pg5oa784yi	Main register	MAIN	t	2026-11-10 09:54:23.774	2026-11-10 09:54:23.774
\.


--
-- TOC entry 4261 (class 0 OID 25471)
-- Dependencies: 252
-- Data for Name: PosRegisterAssignment; Type: TABLE DATA; Schema: public; Owner: saleserp_app
--

COPY public."PosRegisterAssignment" ("organizationId", "membershipId", "storeId", "registerId", "createdAt") FROM stdin;
\.


--
-- TOC entry 4233 (class 0 OID 24707)
-- Dependencies: 224
-- Data for Name: Product; Type: TABLE DATA; Schema: public; Owner: saleserp_app
--

COPY public."Product" (id, "organizationId", "categoryId", name, description, brand, "archivedAt", "createdAt", "updatedAt", "taxTreatment") FROM stdin;
cmwahq9bw000c01mkyqojwqhc	cmwahq7xb000701mkcfcdzwd8	\N	E2E Soap	\N	\N	\N	2026-11-10 09:31:25.244	2026-11-10 09:31:25.244	STANDARD
cmwahqcpr000w01mknjijx211	cmwahqbdd000r01mkhhtzbprt	\N	E2E Offline Cart	\N	\N	\N	2026-11-10 09:31:29.631	2026-11-10 09:31:29.631	STANDARD
cmwahqgy3001901mkgy2i2t65	cmwahqfss001401mkz6brfi77	\N	E2E Gift Bundle	\N	\N	\N	2026-11-10 09:31:35.115	2026-11-10 09:31:35.115	STANDARD
cmwahr686001o01mke62x1v9b	cmwahr4s0001h01mkysk1g2tj	\N	E2E Cola	\N	\N	\N	2026-11-10 09:32:07.878	2026-11-10 09:32:07.878	STANDARD
cmwahrern002701mko75jypqc	cmwahrdgb002201mk0v5dwnm1	\N	E2E Soap	\N	\N	\N	2026-11-10 09:32:18.947	2026-11-10 09:32:18.947	STANDARD
cmwahrgvh002r01mk4kdnxrty	cmwahrfxv002m01mk8ckutzvx	\N	E2E Offline Cart	\N	\N	\N	2026-11-10 09:32:21.677	2026-11-10 09:32:21.677	STANDARD
cmwahrl22003401mkgsl7kdjw	cmwahrjuu002z01mktakod19x	\N	E2E Gift Bundle	\N	\N	\N	2026-11-10 09:32:27.099	2026-11-10 09:32:27.099	STANDARD
cmwahs9pe003j01mky2cerjn4	cmwahs8au003c01mk3zdskrl9	\N	E2E Cola	\N	\N	\N	2026-11-10 09:32:59.042	2026-11-10 09:32:59.042	STANDARD
cmwahwmwa004201mkr4s8nn0l	cmwahwlgx003x01mkelb94jdu	\N	E2E Soap	\N	\N	\N	2026-11-10 09:36:22.762	2026-11-10 09:36:22.762	STANDARD
cmwahwq29004m01mkf3y20sgp	cmwahwoqy004h01mkosccptw3	\N	E2E Offline Cart	\N	\N	\N	2026-11-10 09:36:26.865	2026-11-10 09:36:26.865	STANDARD
cmwahwssg005601mkakoobinn	cmwahwr8z005101mksvhxw7ha	\N	E2E Gift Bundle	\N	\N	\N	2026-11-10 09:36:30.4	2026-11-10 09:36:30.4	STANDARD
cmwahxhxm005l01mkgfgdc5x8	cmwahxgjq005e01mk1jh3ytrw	\N	E2E Cola	\N	\N	\N	2026-11-10 09:37:02.986	2026-11-10 09:37:02.986	STANDARD
cmwaibh3g000601pglznr4xh9	cmwaibfot000101pgxf3f38z0	\N	E2E Soap	\N	\N	\N	2026-11-10 09:47:55.085	2026-11-10 09:47:55.085	STANDARD
cmwaibkmh000q01pgsy1qtqg7	cmwaibjce000l01pg4sbb6oms	\N	E2E Offline Cart	\N	\N	\N	2026-11-10 09:47:59.657	2026-11-10 09:47:59.657	STANDARD
cmwaibmt8001a01pgtf1d1l5h	cmwaiblve001501pgbepc1136	\N	E2E Gift Bundle	\N	\N	\N	2026-11-10 09:48:02.492	2026-11-10 09:48:02.492	STANDARD
cmwaig4eh002g01pgir9ij417	cmwaig35a002b01pgf3gtnedg	\N	E2E Soap	\N	\N	\N	2026-11-10 09:51:31.913	2026-11-10 09:51:31.913	STANDARD
cmwaig6kr003001pgow08wbo2	cmwaig5mp002v01pgxqnw6q8w	\N	E2E Offline Cart	\N	\N	\N	2026-11-10 09:51:34.731	2026-11-10 09:51:34.731	STANDARD
cmwaig9yl003k01pgfsmnleon	cmwaig8oo003f01pgv0mtrwwl	\N	E2E Gift Bundle	\N	\N	\N	2026-11-10 09:51:39.117	2026-11-10 09:51:39.117	STANDARD
cmwaigdf2004m01pgcflv4qun	cmwaigc75004f01pg3es7l5jl	\N	E2E Cola	\N	\N	\N	2026-11-10 09:51:43.598	2026-11-10 09:51:43.598	STANDARD
cmwaigse0005y01pgeazz756t	cmwaigr27005t01pgr1k4pu3r	\N	E2E Soap	\N	\N	\N	2026-11-10 09:52:03	2026-11-10 09:52:03	STANDARD
cmwaigupp006i01pgp2mbdtv0	cmwaigtkk006d01pgpy03dx19	\N	E2E Offline Cart	\N	\N	\N	2026-11-10 09:52:06.013	2026-11-10 09:52:06.013	STANDARD
cmwaigxv8007201pgpqw4vy2b	cmwaigwjq006x01pg31heybci	\N	E2E Gift Bundle	\N	\N	\N	2026-11-10 09:52:10.1	2026-11-10 09:52:10.1	STANDARD
cmwaih1b9008401pg9vndm5nk	cmwaih06g007x01pgtkf9eupe	\N	E2E Cola	\N	\N	\N	2026-11-10 09:52:14.565	2026-11-10 09:52:14.565	STANDARD
cmwaiio2000ai01pgrilirtkm	cmwaiimqw00ad01pg1n6dlk9s	\N	E2E Soap	\N	\N	\N	2026-11-10 09:53:30.696	2026-11-10 09:53:30.696	STANDARD
cmwaiiql900b201pgbfcurjak	cmwaiip9r00ax01pg9jg9qxop	\N	E2E Offline Cart	\N	\N	\N	2026-11-10 09:53:33.981	2026-11-10 09:53:33.981	STANDARD
cmwaiitkg00bm01pgesfuv0lz	cmwaiisg700bh01pgby6qtij5	\N	E2E Gift Bundle	\N	\N	\N	2026-11-10 09:53:37.84	2026-11-10 09:53:37.84	STANDARD
cmwaiiwz300co01pglqclnk0a	cmwaiivw800ch01pg4pk3hhtp	\N	E2E Cola	\N	\N	\N	2026-11-10 09:53:42.255	2026-11-10 09:53:42.255	STANDARD
cmwaijh4400ef01pg029cas8i	cmwaijg7600ea01pgxa6gtkxz	\N	E2E Soap	\N	\N	\N	2026-11-10 09:54:08.356	2026-11-10 09:54:08.356	STANDARD
cmwaijjz400ez01pg8giycpco	cmwaijiqo00eu01pg5eqghgte	\N	E2E Offline Cart	\N	\N	\N	2026-11-10 09:54:12.064	2026-11-10 09:54:12.064	STANDARD
cmwaijmiv00fj01pgl9ufrd3u	cmwaijl6v00fe01pgzb587ypk	\N	E2E Gift Bundle	\N	\N	\N	2026-11-10 09:54:15.367	2026-11-10 09:54:15.367	STANDARD
cmwaijq4o00gl01pgcwuaa2l1	cmwaijozf00ge01pgp6xsvv6u	\N	E2E Cola	\N	\N	\N	2026-11-10 09:54:20.04	2026-11-10 09:54:20.04	STANDARD
\.


--
-- TOC entry 4262 (class 0 OID 25498)
-- Dependencies: 253
-- Data for Name: ProductOption; Type: TABLE DATA; Schema: public; Owner: saleserp_app
--

COPY public."ProductOption" (id, "organizationId", name, "createdAt") FROM stdin;
\.


--
-- TOC entry 4234 (class 0 OID 24715)
-- Dependencies: 225
-- Data for Name: ProductVariant; Type: TABLE DATA; Schema: public; Owner: saleserp_app
--

COPY public."ProductVariant" (id, "productId", sku, barcode, name, "unitPrice", "costPrice", "trackInventory", "createdAt", "updatedAt", "organizationId") FROM stdin;
cmwahq9c3000d01mk6ny9xglp	cmwahq9bw000c01mkyqojwqhc	E2E-1794303081300-POS-DESKTOP	\N	Default	12.50	\N	t	2026-11-10 09:31:25.244	2026-11-10 09:31:25.244	cmwahq7xb000701mkcfcdzwd8
cmwahqcps000x01mk52zkm4hb	cmwahqcpr000w01mknjijx211	E2E-1794303087244-OFFLINE-DESKTOP	\N	Default	7.50	\N	t	2026-11-10 09:31:29.631	2026-11-10 09:31:29.631	cmwahqbdd000r01mkhhtzbprt
cmwahqgy4001a01mkh1m1gheo	cmwahqgy3001901mkgy2i2t65	E2E-1794303092734-RETAIL-DESKTOP	\N	Default	100.00	\N	t	2026-11-10 09:31:35.115	2026-11-10 09:31:35.115	cmwahqfss001401mkz6brfi77
cmwahr687001p01mk23lpwbur	cmwahr686001o01mke62x1v9b	E2E-1794303124580-BUY-DESKTOP	\N	Default	12.50	\N	t	2026-11-10 09:32:07.878	2026-11-10 09:32:07.878	cmwahr4s0001h01mkysk1g2tj
cmwahrero002801mk7oud9p58	cmwahrern002701mko75jypqc	E2E-1794303136295-POS-MOBILE	\N	Default	12.50	\N	t	2026-11-10 09:32:18.947	2026-11-10 09:32:18.947	cmwahrdgb002201mk0v5dwnm1
cmwahrgvi002s01mk30ozcov7	cmwahrgvh002r01mk4kdnxrty	E2E-1794303139944-OFFLINE-MOBILE	\N	Default	7.50	\N	t	2026-11-10 09:32:21.677	2026-11-10 09:32:21.677	cmwahrfxv002m01mk8ckutzvx
cmwahrl23003501mkt4v09xm6	cmwahrl22003401mkgsl7kdjw	E2E-1794303144044-RETAIL-MOBILE	\N	Default	100.00	\N	t	2026-11-10 09:32:27.099	2026-11-10 09:32:27.099	cmwahrjuu002z01mktakod19x
cmwahs9pf003k01mkd080vugt	cmwahs9pe003j01mky2cerjn4	E2E-1794303175701-BUY-MOBILE	\N	Default	12.50	\N	t	2026-11-10 09:32:59.042	2026-11-10 09:32:59.042	cmwahs8au003c01mk3zdskrl9
cmwahwmwd004301mkl2zf0ul5	cmwahwmwa004201mkr4s8nn0l	E2E-1794303379078-POS-DESKTOP	\N	Default	12.50	\N	t	2026-11-10 09:36:22.762	2026-11-10 09:36:22.762	cmwahwlgx003x01mkelb94jdu
cmwahwq2a004n01mkvfyh3xgx	cmwahwq29004m01mkf3y20sgp	E2E-1794303384477-OFFLINE-DESKTOP	\N	Default	7.50	\N	t	2026-11-10 09:36:26.865	2026-11-10 09:36:26.865	cmwahwoqy004h01mkosccptw3
cmwahwssi005701mkh0eb49ef	cmwahwssg005601mkakoobinn	E2E-1794303387886-RETAIL-DESKTOP	\N	Default	100.00	\N	t	2026-11-10 09:36:30.4	2026-11-10 09:36:30.4	cmwahwr8z005101mksvhxw7ha
cmwahxhxn005m01mkxg8a9xx5	cmwahxhxm005l01mkgfgdc5x8	E2E-1794303419701-BUY-DESKTOP	\N	Default	12.50	\N	t	2026-11-10 09:37:02.986	2026-11-10 09:37:02.986	cmwahxgjq005e01mk1jh3ytrw
cmwaibh3l000701pg0afjmblg	cmwaibh3g000601pglznr4xh9	E2E-1794304071149-POS-DESKTOP	\N	Default	12.50	\N	t	2026-11-10 09:47:55.085	2026-11-10 09:47:55.085	cmwaibfot000101pgxf3f38z0
cmwaibkmi000r01pgspb4fcg7	cmwaibkmh000q01pgsy1qtqg7	E2E-1794304077271-OFFLINE-DESKTOP	\N	Default	7.50	\N	t	2026-11-10 09:47:59.657	2026-11-10 09:47:59.657	cmwaibjce000l01pg4sbb6oms
cmwaibmt9001b01pgnihq6w0e	cmwaibmt8001a01pgtf1d1l5h	E2E-1794304080732-RETAIL-DESKTOP	\N	Default	100.00	\N	t	2026-11-10 09:48:02.492	2026-11-10 09:48:02.492	cmwaiblve001501pgbepc1136
cmwaig4ei002h01pgmwxyihe2	cmwaig4eh002g01pgir9ij417	E2E-1794304289482-POS-DESKTOP	\N	Default	12.50	\N	t	2026-11-10 09:51:31.913	2026-11-10 09:51:31.913	cmwaig35a002b01pgf3gtnedg
cmwaig6kt003101pgmnkg6nzk	cmwaig6kr003001pgow08wbo2	E2E-1794304292963-OFFLINE-DESKTOP	\N	Default	7.50	\N	t	2026-11-10 09:51:34.731	2026-11-10 09:51:34.731	cmwaig5mp002v01pgxqnw6q8w
cmwaig9yl003l01pgneteyckm	cmwaig9yl003k01pgfsmnleon	E2E-1794304296645-RETAIL-DESKTOP	\N	Default	100.00	\N	t	2026-11-10 09:51:39.117	2026-11-10 09:51:39.117	cmwaig8oo003f01pgv0mtrwwl
cmwaigdf3004n01pg6p43okic	cmwaigdf2004m01pgcflv4qun	E2E-1794304301483-BUY-DESKTOP	\N	Default	12.50	\N	t	2026-11-10 09:51:43.598	2026-11-10 09:51:43.598	cmwaigc75004f01pg3es7l5jl
cmwaigse2005z01pgfi953zzf	cmwaigse0005y01pgeazz756t	E2E-1794304320709-POS-MOBILE	\N	Default	12.50	\N	t	2026-11-10 09:52:03	2026-11-10 09:52:03	cmwaigr27005t01pgr1k4pu3r
cmwaigupq006j01pgpc12wiiy	cmwaigupp006i01pgp2mbdtv0	E2E-1794304324001-OFFLINE-MOBILE	\N	Default	7.50	\N	t	2026-11-10 09:52:06.013	2026-11-10 09:52:06.013	cmwaigtkk006d01pgpy03dx19
cmwaigxv9007301pg2hife6cx	cmwaigxv8007201pgpqw4vy2b	E2E-1794304327770-RETAIL-MOBILE	\N	Default	100.00	\N	t	2026-11-10 09:52:10.1	2026-11-10 09:52:10.1	cmwaigwjq006x01pg31heybci
cmwaih1ba008501pgl24frmfw	cmwaih1b9008401pg9vndm5nk	E2E-1794304332563-BUY-MOBILE	\N	Default	12.50	\N	t	2026-11-10 09:52:14.565	2026-11-10 09:52:14.565	cmwaih06g007x01pgtkf9eupe
cmwaiio2200aj01pgw5hdlmj5	cmwaiio2000ai01pgrilirtkm	E2E-1794304408459-POS-DESKTOP	\N	Default	12.50	\N	t	2026-11-10 09:53:30.696	2026-11-10 09:53:30.696	cmwaiimqw00ad01pg1n6dlk9s
cmwaiiqlb00b301pgc64hefi3	cmwaiiql900b201pgbfcurjak	E2E-1794304411732-OFFLINE-DESKTOP	\N	Default	7.50	\N	t	2026-11-10 09:53:33.981	2026-11-10 09:53:33.981	cmwaiip9r00ax01pg9jg9qxop
cmwaiitkh00bn01pg232r0mg7	cmwaiitkg00bm01pgesfuv0lz	E2E-1794304415087-RETAIL-DESKTOP	\N	Default	100.00	\N	t	2026-11-10 09:53:37.84	2026-11-10 09:53:37.84	cmwaiisg700bh01pgby6qtij5
cmwaiiwz300cp01pg7sfa3ylo	cmwaiiwz300co01pglqclnk0a	E2E-1794304420307-BUY-DESKTOP	\N	Default	12.50	\N	t	2026-11-10 09:53:42.255	2026-11-10 09:53:42.255	cmwaiivw800ch01pg4pk3hhtp
cmwaijh4500eg01pg877d8ld9	cmwaijh4400ef01pg029cas8i	E2E-1794304446574-POS-MOBILE	\N	Default	12.50	\N	t	2026-11-10 09:54:08.356	2026-11-10 09:54:08.356	cmwaijg7600ea01pgxa6gtkxz
cmwaijjz500f001pg5x16fxeo	cmwaijjz400ez01pg8giycpco	E2E-1794304449373-OFFLINE-MOBILE	\N	Default	7.50	\N	t	2026-11-10 09:54:12.064	2026-11-10 09:54:12.064	cmwaijiqo00eu01pg5eqghgte
cmwaijmiw00fk01pg1xof4qqp	cmwaijmiv00fj01pgl9ufrd3u	E2E-1794304453120-RETAIL-MOBILE	\N	Default	100.00	\N	t	2026-11-10 09:54:15.367	2026-11-10 09:54:15.367	cmwaijl6v00fe01pgzb587ypk
cmwaijq4o00gm01pgccclyon4	cmwaijq4o00gl01pgcwuaa2l1	E2E-1794304458022-BUY-MOBILE	\N	Default	12.50	\N	t	2026-11-10 09:54:20.04	2026-11-10 09:54:20.04	cmwaijozf00ge01pgp6xsvv6u
\.


--
-- TOC entry 4263 (class 0 OID 25514)
-- Dependencies: 254
-- Data for Name: ProductVariantOption; Type: TABLE DATA; Schema: public; Owner: saleserp_app
--

COPY public."ProductVariantOption" ("organizationId", "variantId", "optionId", value) FROM stdin;
\.


--
-- TOC entry 4264 (class 0 OID 25537)
-- Dependencies: 255
-- Data for Name: Promotion; Type: TABLE DATA; Schema: public; Owner: saleserp_app
--

COPY public."Promotion" (id, "organizationId", name, code, type, value, "maxRedemptions", "redemptionCount", active, "createdAt", "updatedAt", "minimumSubtotal", "startsOn", "endsOn") FROM stdin;
cmwahqhhu001e01mk6m67xgs5	cmwahqfss001401mkz6brfi77	E2E Ten Percent	E2E1794303092734RETAILDESKTOP	PERCENTAGE	10.00	\N	0	t	2026-11-10 09:31:35.826	2026-11-10 09:31:35.826	0.00	\N	\N
cmwahrlao003901mk39z6197p	cmwahrjuu002z01mktakod19x	E2E Ten Percent	E2E1794303144044RETAILMOBILE	PERCENTAGE	10.00	\N	0	t	2026-11-10 09:32:27.408	2026-11-10 09:32:27.408	0.00	\N	\N
cmwahwt5r005b01mk3h9ytftf	cmwahwr8z005101mksvhxw7ha	E2E Ten Percent	E2E1794303387886RETAILDESKTOP	PERCENTAGE	10.00	\N	0	t	2026-11-10 09:36:30.879	2026-11-10 09:36:30.879	0.00	\N	\N
cmwaibn2p001f01pgt3r0aq2s	cmwaiblve001501pgbepc1136	E2E Ten Percent	E2E1794304080732RETAILDESKTOP	PERCENTAGE	10.00	\N	1	t	2026-11-10 09:48:02.833	2026-11-10 09:48:03.91	0.00	\N	\N
cmwaiga81003p01pg7j6qp8kt	cmwaig8oo003f01pgv0mtrwwl	E2E Ten Percent	E2E1794304296645RETAILDESKTOP	PERCENTAGE	10.00	\N	1	t	2026-11-10 09:51:39.457	2026-11-10 09:51:40.473	0.00	\N	\N
cmwaigy4c007701pg19s5f4e6	cmwaigwjq006x01pg31heybci	E2E Ten Percent	E2E1794304327770RETAILMOBILE	PERCENTAGE	10.00	\N	1	t	2026-11-10 09:52:10.428	2026-11-10 09:52:11.629	0.00	\N	\N
cmwaiituq00br01pgyrviwb0y	cmwaiisg700bh01pgby6qtij5	E2E Ten Percent	E2E1794304415087RETAILDESKTOP	PERCENTAGE	10.00	\N	1	t	2026-11-10 09:53:38.21	2026-11-10 09:53:39.353	0.00	\N	\N
cmwaijmvc00fo01pgh0545fyw	cmwaijl6v00fe01pgzb587ypk	E2E Ten Percent	E2E1794304453120RETAILMOBILE	PERCENTAGE	10.00	\N	1	t	2026-11-10 09:54:15.816	2026-11-10 09:54:17.111	0.00	\N	\N
\.


--
-- TOC entry 4268 (class 0 OID 25676)
-- Dependencies: 259
-- Data for Name: PromotionProduct; Type: TABLE DATA; Schema: public; Owner: saleserp_app
--

COPY public."PromotionProduct" ("organizationId", "promotionId", "productId") FROM stdin;
\.


--
-- TOC entry 4246 (class 0 OID 25007)
-- Dependencies: 237
-- Data for Name: PurchaseOrder; Type: TABLE DATA; Schema: public; Owner: saleserp_app
--

COPY public."PurchaseOrder" (id, "organizationId", "storeId", "supplierId", number, status, subtotal, "expectedAt", notes, "createdAt", "updatedAt", "nextFollowUpAt") FROM stdin;
cmwahr6is001t01mk612nmr6c	cmwahr4s0001h01mkysk1g2tj	cmwahr4s2001j01mkw0h53qo7	cmwahr5zw001m01mkvus947gz	1	RECEIVED	160.00	\N	\N	2026-11-10 09:32:08.26	2026-11-10 09:32:08.458	\N
cmwahs9zg003o01mk6nh5id99	cmwahs8au003c01mk3zdskrl9	cmwahs8ay003e01mk81y69crt	cmwahs9gn003h01mkjr93y2ws	1	RECEIVED	160.00	\N	\N	2026-11-10 09:32:59.404	2026-11-10 09:32:59.66	\N
cmwahxi7q005q01mk4fcciqqz	cmwahxgjq005e01mk1jh3ytrw	cmwahxgjt005g01mk2foi7l07	cmwahxhoh005j01mk5ruvzs4d	1	RECEIVED	160.00	\N	\N	2026-11-10 09:37:03.35	2026-11-10 09:37:03.512	\N
pg_dump: processing data for table "public.ProductVariant"
pg_dump: dumping contents of table "public.ProductVariant"
pg_dump: processing data for table "public.ProductVariantOption"
pg_dump: dumping contents of table "public.ProductVariantOption"
pg_dump: processing data for table "public.Promotion"
pg_dump: dumping contents of table "public.Promotion"
pg_dump: processing data for table "public.PromotionProduct"
pg_dump: dumping contents of table "public.PromotionProduct"
pg_dump: processing data for table "public.PurchaseOrder"
pg_dump: dumping contents of table "public.PurchaseOrder"
pg_dump: processing data for table "public.PurchaseOrderItem"
pg_dump: dumping contents of table "public.PurchaseOrderItem"
pg_dump: processing data for table "public.Refund"
pg_dump: dumping contents of table "public.Refund"
pg_dump: processing data for table "public.RegisterShift"
pg_dump: dumping contents of table "public.RegisterShift"
pg_dump: processing data for table "public.SaleReturn"
pg_dump: dumping contents of table "public.SaleReturn"
pg_dump: processing data for table "public.SaleReturnItem"
pg_dump: dumping contents of table "public.SaleReturnItem"
cmwahxj0l006201mklq23hfgh	cmwahxgjq005e01mk1jh3ytrw	cmwahxgjt005g01mk2foi7l07	cmwahxhoh005j01mk5ruvzs4d	2	CANCELLED	0.00	\N	\N	2026-11-10 09:37:04.39	2026-11-10 09:37:04.741	\N
cmwaigdyn004r01pgbhl9apeb	cmwaigc75004f01pg3es7l5jl	cmwaigc77004h01pg05lcbt7g	cmwaigd40004k01pge8386o0w	1	RECEIVED	160.00	\N	\N	2026-11-10 09:51:44.303	2026-11-10 09:51:44.72	\N
cmwaigf5d005301pga6soj3r2	cmwaigc75004f01pg3es7l5jl	cmwaigc77004h01pg05lcbt7g	cmwaigd40004k01pge8386o0w	2	CANCELLED	0.00	\N	\N	2026-11-10 09:51:45.841	2026-11-10 09:51:46.046	\N
cmwaih1kz008901pg3hvkacy7	cmwaih06g007x01pgtkf9eupe	cmwaih06h007z01pgvrpcis48	cmwaih13d008201pgm0xvmhnm	1	RECEIVED	160.00	\N	\N	2026-11-10 09:52:14.915	2026-11-10 09:52:15.12	\N
cmwaih2i7008l01pgg8rsew98	cmwaih06g007x01pgtkf9eupe	cmwaih06h007z01pgvrpcis48	cmwaih13d008201pgm0xvmhnm	2	CANCELLED	0.00	\N	\N	2026-11-10 09:52:16.111	2026-11-10 09:52:16.363	\N
cmwaiix9100ct01pgz5iyxfal	cmwaiivw800ch01pg4pk3hhtp	cmwaiivwb00cj01pghjc96170	cmwaiiwqs00cm01pgyas5stce	1	RECEIVED	160.00	\N	\N	2026-11-10 09:53:42.613	2026-11-10 09:53:42.811	\N
cmwaiiy3f00d501pgwyycpzb7	cmwaiivw800ch01pg4pk3hhtp	cmwaiivwb00cj01pghjc96170	cmwaiiwqs00cm01pgyas5stce	2	CANCELLED	0.00	\N	\N	2026-11-10 09:53:43.707	2026-11-10 09:53:43.858	\N
cmwaijqdv00gq01pglav38ny5	cmwaijozf00ge01pgp6xsvv6u	cmwaijozh00gg01pg5vz62wuy	cmwaijpw900gj01pg90vtiu8k	1	RECEIVED	160.00	\N	\N	2026-11-10 09:54:20.371	2026-11-10 09:54:20.546	\N
cmwaijr4b00h201pgh2rmc78i	cmwaijozf00ge01pgp6xsvv6u	cmwaijozh00gg01pg5vz62wuy	cmwaijpw900gj01pg90vtiu8k	2	CANCELLED	0.00	\N	\N	2026-11-10 09:54:21.323	2026-11-10 09:54:21.491	\N
\.


--
-- TOC entry 4247 (class 0 OID 25016)
-- Dependencies: 238
-- Data for Name: PurchaseOrderItem; Type: TABLE DATA; Schema: public; Owner: saleserp_app
--

COPY public."PurchaseOrderItem" (id, "purchaseOrderId", "variantId", "productName", sku, "orderedQuantity", "receivedQuantity", "unitCost", "lineTotal") FROM stdin;
cmwahr6iu001u01mk241wx8e3	cmwahr6is001t01mk612nmr6c	cmwahr687001p01mk23lpwbur	E2E Cola	E2E-1794303124580-BUY-DESKTOP	20	20	8.00	160.00
cmwahs9zi003p01mkpv51ri3h	cmwahs9zg003o01mk6nh5id99	cmwahs9pf003k01mkd080vugt	E2E Cola	E2E-1794303175701-BUY-MOBILE	20	20	8.00	160.00
cmwahxi7s005r01mkank0vmcq	cmwahxi7q005q01mk4fcciqqz	cmwahxhxn005m01mkxg8a9xx5	E2E Cola	E2E-1794303419701-BUY-DESKTOP	20	20	8.00	160.00
cmwahxj0n006301mkjcimxyev	cmwahxj0l006201mklq23hfgh	cmwahxhxn005m01mkxg8a9xx5	E2E Cola	E2E-1794303419701-BUY-DESKTOP	1	0	0.00	0.00
cmwaigdyq004s01pg6bn05zwb	cmwaigdyn004r01pgbhl9apeb	cmwaigdf3004n01pg6p43okic	E2E Cola	E2E-1794304301483-BUY-DESKTOP	20	20	8.00	160.00
cmwaigf5f005401pg1mr2fekt	cmwaigf5d005301pga6soj3r2	cmwaigdf3004n01pg6p43okic	E2E Cola	E2E-1794304301483-BUY-DESKTOP	1	0	0.00	0.00
cmwaih1kz008a01pg3v0opnld	cmwaih1kz008901pg3hvkacy7	cmwaih1ba008501pgl24frmfw	E2E Cola	E2E-1794304332563-BUY-MOBILE	20	20	8.00	160.00
cmwaih2i9008m01pge40w55t9	cmwaih2i7008l01pgg8rsew98	cmwaih1ba008501pgl24frmfw	E2E Cola	E2E-1794304332563-BUY-MOBILE	1	0	0.00	0.00
cmwaiix9200cu01pg2mdebxu4	cmwaiix9100ct01pgz5iyxfal	cmwaiiwz300cp01pg7sfa3ylo	E2E Cola	E2E-1794304420307-BUY-DESKTOP	20	20	8.00	160.00
cmwaiiy3f00d601pgtj13eelb	cmwaiiy3f00d501pgwyycpzb7	cmwaiiwz300cp01pg7sfa3ylo	E2E Cola	E2E-1794304420307-BUY-DESKTOP	1	0	0.00	0.00
cmwaijqdw00gr01pgcsbfjyeq	cmwaijqdv00gq01pglav38ny5	cmwaijq4o00gm01pgccclyon4	E2E Cola	E2E-1794304458022-BUY-MOBILE	20	20	8.00	160.00
cmwaijr4b00h301pg1b14wmxf	cmwaijr4b00h201pgh2rmc78i	cmwaijq4o00gm01pgccclyon4	E2E Cola	E2E-1794304458022-BUY-MOBILE	1	0	0.00	0.00
\.


--
-- TOC entry 4252 (class 0 OID 25196)
-- Dependencies: 243
-- Data for Name: Refund; Type: TABLE DATA; Schema: public; Owner: saleserp_app
--

COPY public."Refund" (id, "organizationId", "storeId", "orderId", "registerShiftId", "createdById", amount, reason, "idempotencyKey", "createdAt", "cashRefundAmount") FROM stdin;
cmwaibo5y001v01pgk7t8k4a7	cmwaiblve001501pgbepc1136	cmwaiblvf001701pg6o5pqii3	cmwaibnsy001m01pgcki84lae	cmwaibngs001k01pgcurzuzpx	cmwaiblvd001401pgwto8faaw	10.00	E2E partial refund	9204bdc1-b600-4ef3-86c5-e26ce9ca671f	2026-11-10 09:48:04.246	9.73
cmwaibodt001y01pgzy5r33h9	cmwaiblve001501pgbepc1136	cmwaiblvf001701pg6o5pqii3	cmwaibnsy001m01pgcki84lae	cmwaibngs001k01pgcurzuzpx	cmwaiblvd001401pgwto8faaw	90.00	E2E returned item	f08ae31d-5bc2-466e-8620-55abfe95e425	2026-11-10 09:48:04.529	87.50
cmwaigbab004501pg4chvb5q6	cmwaig8oo003f01pgv0mtrwwl	cmwaig8oq003h01pg52w7kv7t	cmwaigawh003w01pgbw8cfjs5	cmwaigal0003u01pg7405ccd0	cmwaig8om003e01pguo7m647g	10.00	E2E partial refund	73d12181-1ac1-4c3f-a2ec-5b55f6d535da	2026-11-10 09:51:40.835	9.73
cmwaigbh8004801pg6mii21ub	cmwaig8oo003f01pgv0mtrwwl	cmwaig8oq003h01pg52w7kv7t	cmwaigawh003w01pgbw8cfjs5	cmwaigal0003u01pg7405ccd0	cmwaig8om003e01pguo7m647g	90.00	E2E returned item	dfa2af8a-af1b-4eed-80eb-0ac7c0247676	2026-11-10 09:51:41.084	87.50
cmwaigz9q007n01pgeucc7nu1	cmwaigwjq006x01pg31heybci	cmwaigwjs006z01pghpv4rhtr	cmwaigyw0007e01pggje0jfqt	cmwaigyl4007c01pgjn862ob7	cmwaigwjp006w01pg975n2vhw	10.00	E2E partial refund	5ddb11f1-3cd3-4854-868d-e69e8023c3e4	2026-11-10 09:52:11.918	9.73
cmwaigzgl007q01pgwzzjks6e	cmwaigwjq006x01pg31heybci	cmwaigwjs006z01pghpv4rhtr	cmwaigyw0007e01pggje0jfqt	cmwaigyl4007c01pgjn862ob7	cmwaigwjp006w01pg975n2vhw	90.00	E2E returned item	6f968d8a-8b26-4e5b-920b-45965cba1c7a	2026-11-10 09:52:12.165	87.50
cmwaiiuyk00c701pgdzmz27g6	cmwaiisg700bh01pgby6qtij5	cmwaiisg900bj01pg1d4045iw	cmwaiiuma00by01pgdgc8r126	cmwaiiubt00bw01pgol29bbd7	cmwaiisg500bg01pgi1qtrtwt	10.00	E2E partial refund	65fb1466-2234-4515-8827-106fe0ac61b8	2026-11-10 09:53:39.644	9.73
cmwaiiv6g00ca01pgzb339kb9	cmwaiisg700bh01pgby6qtij5	cmwaiisg900bj01pg1d4045iw	cmwaiiuma00by01pgdgc8r126	cmwaiiubt00bw01pgol29bbd7	cmwaiisg500bg01pgi1qtrtwt	90.00	E2E returned item	cfe5cd3d-9f3c-4c56-b8ba-75a8839fff13	2026-11-10 09:53:39.928	87.50
cmwaijo3500g401pggwjahh32	cmwaijl6v00fe01pgzb587ypk	cmwaijl6w00fg01pgvmns9z98	cmwaijnrr00fv01pgah32ivs1	cmwaijnf700ft01pg0jawe6nu	cmwaijl6u00fd01pg1p105tfj	10.00	E2E partial refund	081ea8a2-6cc4-4824-8b5e-db4db055f35b	2026-11-10 09:54:17.393	9.73
cmwaijo9900g701pg5ua35xnj	cmwaijl6v00fe01pgzb587ypk	cmwaijl6w00fg01pgvmns9z98	cmwaijnrr00fv01pgah32ivs1	cmwaijnf700ft01pg0jawe6nu	cmwaijl6u00fd01pg1p105tfj	90.00	E2E returned item	ccb0709d-9453-4ef7-b20c-862094f39d62	2026-11-10 09:54:17.613	87.50
\.


--
-- TOC entry 4251 (class 0 OID 25148)
-- Dependencies: 242
-- Data for Name: RegisterShift; Type: TABLE DATA; Schema: public; Owner: saleserp_app
--

COPY public."RegisterShift" (id, "organizationId", "storeId", "openedById", "closedById", "openingCash", "closingCash", "cashVariance", note, "openedAt", "closedAt", "expectedCash", "cashSales", "cashRefunds", "registerId") FROM stdin;
cmwahq9sh000h01mkpu3awe47	cmwahq7xb000701mkcfcdzwd8	cmwahq7xj000901mkz86uiqr5	cmwahq7x1000601mkrnnbiopi	\N	0.00	\N	\N	\N	2026-11-10 09:31:25.841	\N	\N	\N	\N	cmwahq7xl000a01mkts36koo4
cmwahqcx7001101mkrobjem06	cmwahqbdd000r01mkhhtzbprt	cmwahqbdf000t01mkwfx3mvy9	cmwahqbdc000q01mkwmkux8uf	\N	0.00	\N	\N	\N	2026-11-10 09:31:29.899	\N	\N	\N	\N	cmwahqbdg000u01mksa2o0l4b
cmwahreyq002c01mk6q3pkeky	cmwahrdgb002201mk0v5dwnm1	cmwahrdgd002401mkr3nmk74u	cmwahrdg9002101mkeapg6xha	\N	0.00	\N	\N	\N	2026-11-10 09:32:19.202	\N	\N	\N	\N	cmwahrdgf002501mk1ru6mbof
cmwahrh22002w01mktaaz07oh	cmwahrfxv002m01mk8ckutzvx	cmwahrfxx002o01mkidqaft0w	cmwahrfxu002l01mk0wtk9j4g	\N	0.00	\N	\N	\N	2026-11-10 09:32:21.914	\N	\N	\N	\N	cmwahrfxx002p01mk6t9ves4q
cmwahwnbf004701mk8npbdivf	cmwahwlgx003x01mkelb94jdu	cmwahwlh1003z01mk5k8szpbb	cmwahwlgo003w01mkm1jx2z3b	\N	0.00	\N	\N	\N	2026-11-10 09:36:23.307	\N	\N	\N	\N	cmwahwlh4004001mkkjzdfanh
cmwahwq9o004r01mk2r01a2dh	cmwahwoqy004h01mkosccptw3	cmwahwor0004j01mkmetx240m	cmwahwoqx004g01mk927j3e0z	\N	0.00	\N	\N	\N	2026-11-10 09:36:27.132	\N	\N	\N	\N	cmwahwor1004k01mkh3d5rtmp
cmwahxjla006601mk1cm76ev8	cmwahxgjq005e01mk1jh3ytrw	cmwahxgjt005g01mk2foi7l07	cmwahxgjo005d01mkcqo1kgsh	\N	0.00	\N	\N	\N	2026-11-10 09:37:05.134	\N	\N	\N	\N	cmwahxgjv005h01mkjnzlw31i
cmwaibhli000b01pg465cczzk	cmwaibfot000101pgxf3f38z0	cmwaibfp1000301pgh7jnowg3	cmwaibfon000001pggm05pspr	\N	0.00	\N	\N	\N	2026-11-10 09:47:55.734	\N	\N	\N	\N	cmwaibfp4000401pgpniig437
cmwaibkt3000v01pgv4kh4kqw	cmwaibjce000l01pg4sbb6oms	cmwaibjcj000n01pgmbf231cu	cmwaibjcb000k01pgp9w783uc	\N	0.00	\N	\N	\N	2026-11-10 09:47:59.895	\N	\N	\N	\N	cmwaibjcl000o01pglqkdepq5
cmwaibngs001k01pgcurzuzpx	cmwaiblve001501pgbepc1136	cmwaiblvf001701pg6o5pqii3	cmwaiblvd001401pgwto8faaw	\N	0.00	\N	\N	\N	2026-11-10 09:48:03.34	\N	\N	\N	\N	cmwaiblvg001801pgs18n44e3
cmwaig4mj002l01pgw7pjqbrt	cmwaig35a002b01pgf3gtnedg	cmwaig35b002d01pgwo7pazh8	cmwaig359002a01pgt2arwo9p	\N	0.00	\N	\N	\N	2026-11-10 09:51:32.203	\N	\N	\N	\N	cmwaig35c002e01pgkrevlc5q
cmwaig6s6003501pg2kjm0pus	cmwaig5mp002v01pgxqnw6q8w	cmwaig5mq002x01pgpewvbitd	cmwaig5mn002u01pg6zf6i1ej	\N	0.00	\N	\N	\N	2026-11-10 09:51:34.998	\N	\N	\N	\N	cmwaig5mr002y01pgjx7v80fm
cmwaigal0003u01pg7405ccd0	cmwaig8oo003f01pgv0mtrwwl	cmwaig8oq003h01pg52w7kv7t	cmwaig8om003e01pguo7m647g	\N	0.00	\N	\N	\N	2026-11-10 09:51:39.924	\N	\N	\N	\N	cmwaig8or003i01pg7hba88zb
cmwaigfi6005701pgmhcsk30v	cmwaigc75004f01pg3es7l5jl	cmwaigc77004h01pg05lcbt7g	cmwaigc75004e01pgbcnzn5hg	\N	0.00	\N	\N	\N	2026-11-10 09:51:46.302	\N	\N	\N	\N	cmwaigc78004i01pgfr9lxon7
cmwaigsl0006301pgeieid8tw	cmwaigr27005t01pgr1k4pu3r	cmwaigr28005v01pg3asfcepf	cmwaigr26005s01pgashbo3u9	\N	0.00	\N	\N	\N	2026-11-10 09:52:03.252	\N	\N	\N	\N	cmwaigr29005w01pge2lkz2r9
cmwaigv6b006n01pg42p5xsks	cmwaigtkk006d01pgpy03dx19	cmwaigtkl006f01pg8zzo0q04	cmwaigtkj006c01pg58sv6ldj	\N	0.00	\N	\N	\N	2026-11-10 09:52:06.611	\N	\N	\N	\N	cmwaigtkm006g01pgojalnoom
cmwaigyl4007c01pgjn862ob7	cmwaigwjq006x01pg31heybci	cmwaigwjs006z01pghpv4rhtr	cmwaigwjp006w01pg975n2vhw	\N	0.00	\N	\N	\N	2026-11-10 09:52:11.032	\N	\N	\N	\N	cmwaigwjs007001pgc6fj3nsj
cmwaih32b008p01pg39nth6wa	cmwaih06g007x01pgtkf9eupe	cmwaih06h007z01pgvrpcis48	cmwaih06f007w01pgeobpuo9b	\N	0.00	\N	\N	\N	2026-11-10 09:52:16.835	\N	\N	\N	\N	cmwaih06i008001pg7img1f6d
cmwaiio8n00an01pgkjcbjpji	cmwaiimqw00ad01pg1n6dlk9s	cmwaiimqy00af01pg7i56f32l	cmwaiimqv00ac01pgyget1wg9	\N	0.00	\N	\N	\N	2026-11-10 09:53:30.935	\N	\N	\N	\N	cmwaiimqy00ag01pgmoxoas0s
cmwaiiqs300b701pgpdwqiopt	cmwaiip9r00ax01pg9jg9qxop	cmwaiip9t00az01pgd2aa0u01	cmwaiip9q00aw01pghcj9zt31	\N	0.00	\N	\N	\N	2026-11-10 09:53:34.227	\N	\N	\N	\N	cmwaiip9t00b001pgggyhjblm
cmwaiiubt00bw01pgol29bbd7	cmwaiisg700bh01pgby6qtij5	cmwaiisg900bj01pg1d4045iw	cmwaiisg500bg01pgi1qtrtwt	\N	0.00	\N	\N	\N	2026-11-10 09:53:38.825	\N	\N	\N	\N	cmwaiisga00bk01pgwsqevxf8
cmwaiiyf100d901pguac3ef01	cmwaiivw800ch01pg4pk3hhtp	cmwaiivwb00cj01pghjc96170	cmwaiivw700cg01pgsiq6fmws	\N	0.00	\N	\N	\N	2026-11-10 09:53:44.125	\N	\N	\N	\N	cmwaiivwb00ck01pghoz049di
cmwaijhb300ek01pgmskf9bbr	cmwaijg7600ea01pgxa6gtkxz	cmwaijg7800ec01pg19qomv9z	cmwaijg7600e901pglm79xjh3	\N	0.00	\N	\N	\N	2026-11-10 09:54:08.607	\N	\N	\N	\N	cmwaijg7800ed01pg6bu1c1jy
cmwaijk7u00f401pgyu4rqb3c	cmwaijiqo00eu01pg5eqghgte	cmwaijiqx00ew01pgkbovfnh7	cmwaijiqi00et01pggdygfbi5	\N	0.00	\N	\N	\N	2026-11-10 09:54:12.378	\N	\N	\N	\N	cmwaijir100ex01pgd6k202th
cmwaijnf700ft01pg0jawe6nu	cmwaijl6v00fe01pgzb587ypk	cmwaijl6w00fg01pgvmns9z98	cmwaijl6u00fd01pg1p105tfj	\N	0.00	\N	\N	\N	2026-11-10 09:54:16.531	\N	\N	\N	\N	cmwaijl6x00fh01pgmhnckjyf
cmwaijrgf00h601pgpfuxl5uz	cmwaijozf00ge01pgp6xsvv6u	cmwaijozh00gg01pg5vz62wuy	cmwaijoze00gd01pgl3zl1j13	\N	0.00	\N	\N	\N	2026-11-10 09:54:21.759	\N	\N	\N	\N	cmwaijozh00gh01pgsp9tniq2
\.


--
-- TOC entry 4253 (class 0 OID 25205)
-- Dependencies: 244
-- Data for Name: SaleReturn; Type: TABLE DATA; Schema: public; Owner: saleserp_app
--

COPY public."SaleReturn" (id, "organizationId", "storeId", "orderId", "refundId", "createdById", reason, "createdAt") FROM stdin;
cmwaiboe1002001pgxm71pv7q	cmwaiblve001501pgbepc1136	cmwaiblvf001701pg6o5pqii3	cmwaibnsy001m01pgcki84lae	cmwaibodt001y01pgzy5r33h9	cmwaiblvd001401pgwto8faaw	E2E returned item	2026-11-10 09:48:04.537
cmwaigbhd004a01pgeltgpzx8	cmwaig8oo003f01pgv0mtrwwl	cmwaig8oq003h01pg52w7kv7t	cmwaigawh003w01pgbw8cfjs5	cmwaigbh8004801pg6mii21ub	cmwaig8om003e01pguo7m647g	E2E returned item	2026-11-10 09:51:41.089
cmwaigzgp007s01pg0t8eti00	cmwaigwjq006x01pg31heybci	cmwaigwjs006z01pghpv4rhtr	cmwaigyw0007e01pggje0jfqt	cmwaigzgl007q01pgwzzjks6e	cmwaigwjp006w01pg975n2vhw	E2E returned item	2026-11-10 09:52:12.169
cmwaiiv6o00cc01pg9eh9kiys	cmwaiisg700bh01pgby6qtij5	cmwaiisg900bj01pg1d4045iw	cmwaiiuma00by01pgdgc8r126	cmwaiiv6g00ca01pgzb339kb9	cmwaiisg500bg01pgi1qtrtwt	E2E returned item	2026-11-10 09:53:39.936
cmwaijo9d00g901pg8nxskaqd	cmwaijl6v00fe01pgzb587ypk	cmwaijl6w00fg01pgvmns9z98	cmwaijnrr00fv01pgah32ivs1	cmwaijo9900g701pg5ua35xnj	cmwaijl6u00fd01pg1p105tfj	E2E returned item	2026-11-10 09:54:17.617
\.


--
-- TOC entry 4254 (class 0 OID 25213)
-- Dependencies: 245
-- Data for Name: SaleReturnItem; Type: TABLE DATA; Schema: public; Owner: saleserp_app
--

COPY public."SaleReturnItem" (id, "saleReturnId", "orderItemId", quantity, restocked, refunded) FROM stdin;
pg_dump: processing data for table "public.Session"
pg_dump: dumping contents of table "public.Session"
pg_dump: processing data for table "public.StockTransfer"
pg_dump: dumping contents of table "public.StockTransfer"
pg_dump: processing data for table "public.Store"
pg_dump: dumping contents of table "public.Store"
pg_dump: processing data for table "public.SubscriptionPackage"
pg_dump: dumping contents of table "public.SubscriptionPackage"
pg_dump: processing data for table "public.SubscriptionPayment"
pg_dump: dumping contents of table "public.SubscriptionPayment"
pg_dump: processing data for table "public.Supplier"
pg_dump: dumping contents of table "public.Supplier"
pg_dump: processing data for table "public.SupplierCreditNote"
pg_dump: dumping contents of table "public.SupplierCreditNote"
pg_dump: processing data for table "public.SupplierFollowUp"
pg_dump: dumping contents of table "public.SupplierFollowUp"
pg_dump: processing data for table "public.SupplierInvoice"
pg_dump: dumping contents of table "public.SupplierInvoice"
pg_dump: processing data for table "public.SupplierInvoicePayment"
pg_dump: dumping contents of table "public.SupplierInvoicePayment"
pg_dump: processing data for table "public.SupplierReturn"
pg_dump: dumping contents of table "public.SupplierReturn"
cmwaiboe2002101pg2emcs5ua	cmwaiboe1002001pgxm71pv7q	cmwaibnsz001n01pgrsozecb8	1	t	90.00
cmwaigbhe004b01pgm5dqnvub	cmwaigbhd004a01pgeltgpzx8	cmwaigawi003x01pg5eymhwok	1	t	90.00
cmwaigzgq007t01pgo9cqk968	cmwaigzgp007s01pg0t8eti00	cmwaigyw1007f01pgpyod2qbf	1	t	90.00
cmwaiiv6p00cd01pgjgf5hney	cmwaiiv6o00cc01pg9eh9kiys	cmwaiiuma00bz01pg24k2q3nv	1	t	90.00
cmwaijo9e00ga01pgfkwespwd	cmwaijo9d00g901pg8nxskaqd	cmwaijnrs00fw01pgog061bfr	1	t	90.00
\.


--
-- TOC entry 4243 (class 0 OID 24794)
-- Dependencies: 234
-- Data for Name: Session; Type: TABLE DATA; Schema: public; Owner: saleserp_app
--

COPY public."Session" ("sessionToken", "userId", expires) FROM stdin;
\.


--
-- TOC entry 4248 (class 0 OID 25056)
-- Dependencies: 239
-- Data for Name: StockTransfer; Type: TABLE DATA; Schema: public; Owner: saleserp_app
--

COPY public."StockTransfer" (id, "organizationId", "fromStoreId", "toStoreId", "variantId", "createdById", quantity, reason, "createdAt") FROM stdin;
\.


--
-- TOC entry 4231 (class 0 OID 24690)
-- Dependencies: 222
-- Data for Name: Store; Type: TABLE DATA; Schema: public; Owner: saleserp_app
--

COPY public."Store" (id, "organizationId", name, code, address, active, "createdAt", "updatedAt") FROM stdin;
cmwafxmhj000301mkwkaewtob	cmwafxmh9000101mkr77595vh	Osu	OSU	\N	t	2026-11-10 08:41:09.655	2026-11-10 08:41:09.655
cmwahq7xj000901mkz86uiqr5	cmwahq7xb000701mkcfcdzwd8	Osu	OSU	\N	t	2026-11-10 09:31:23.431	2026-11-10 09:31:23.431
cmwahqbdf000t01mkwfx3mvy9	cmwahqbdd000r01mkhhtzbprt	Osu	OSU	\N	t	2026-11-10 09:31:27.891	2026-11-10 09:31:27.891
cmwahqfst001601mksa4f98lc	cmwahqfss001401mkz6brfi77	Osu	OSU	\N	t	2026-11-10 09:31:33.629	2026-11-10 09:31:33.629
cmwahr4s2001j01mkw0h53qo7	cmwahr4s0001h01mkysk1g2tj	Osu	OSU	\N	t	2026-11-10 09:32:06.003	2026-11-10 09:32:06.003
cmwahrdgd002401mkr3nmk74u	cmwahrdgb002201mk0v5dwnm1	Osu	OSU	\N	t	2026-11-10 09:32:17.245	2026-11-10 09:32:17.245
cmwahrfxx002o01mkidqaft0w	cmwahrfxv002m01mk8ckutzvx	Osu	OSU	\N	t	2026-11-10 09:32:20.469	2026-11-10 09:32:20.469
cmwahrjux003101mk568coob7	cmwahrjuu002z01mktakod19x	Osu	OSU	\N	t	2026-11-10 09:32:25.545	2026-11-10 09:32:25.545
cmwahs8ay003e01mk81y69crt	cmwahs8au003c01mk3zdskrl9	Osu	OSU	\N	t	2026-11-10 09:32:57.226	2026-11-10 09:32:57.226
cmwahwlh1003z01mk5k8szpbb	cmwahwlgx003x01mkelb94jdu	Osu	OSU	\N	t	2026-11-10 09:36:20.917	2026-11-10 09:36:20.917
cmwahwor0004j01mkmetx240m	cmwahwoqy004h01mkosccptw3	Osu	OSU	\N	t	2026-11-10 09:36:25.164	2026-11-10 09:36:25.164
cmwahwr91005301mk3rn80y98	cmwahwr8z005101mksvhxw7ha	Osu	OSU	\N	t	2026-11-10 09:36:28.405	2026-11-10 09:36:28.405
cmwahxgjt005g01mk2foi7l07	cmwahxgjq005e01mk1jh3ytrw	Osu	OSU	\N	t	2026-11-10 09:37:01.193	2026-11-10 09:37:01.193
cmwaibfp1000301pgh7jnowg3	cmwaibfot000101pgxf3f38z0	Osu	OSU	\N	t	2026-11-10 09:47:53.269	2026-11-10 09:47:53.269
cmwaibjcj000n01pgmbf231cu	cmwaibjce000l01pg4sbb6oms	Osu	OSU	\N	t	2026-11-10 09:47:58.003	2026-11-10 09:47:58.003
cmwaiblvf001701pg6o5pqii3	cmwaiblve001501pgbepc1136	Osu	OSU	\N	t	2026-11-10 09:48:01.275	2026-11-10 09:48:01.275
cmwaig0n2002701pgw6rikbae	cmwaig0n0002501pgevg2ftuo	Osu	OSU	\N	t	2026-11-10 09:51:27.038	2026-11-10 09:51:27.038
cmwaig35b002d01pgwo7pazh8	cmwaig35a002b01pgf3gtnedg	Osu	OSU	\N	t	2026-11-10 09:51:30.287	2026-11-10 09:51:30.287
pg_dump: processing data for table "public.SupplierReturnItem"
pg_dump: dumping contents of table "public.SupplierReturnItem"
pg_dump: processing data for table "public.TaxRateSetting"
pg_dump: dumping contents of table "public.TaxRateSetting"
pg_dump: processing data for table "public.User"
pg_dump: dumping contents of table "public.User"
cmwaig5mq002x01pgpewvbitd	cmwaig5mp002v01pgxqnw6q8w	Osu	OSU	\N	t	2026-11-10 09:51:33.506	2026-11-10 09:51:33.506
cmwaig8oq003h01pg52w7kv7t	cmwaig8oo003f01pgv0mtrwwl	Osu	OSU	\N	t	2026-11-10 09:51:37.466	2026-11-10 09:51:37.466
cmwaigc77004h01pg05lcbt7g	cmwaigc75004f01pg3es7l5jl	Osu	OSU	\N	t	2026-11-10 09:51:42.019	2026-11-10 09:51:42.019
cmwaiggzt005j01pge4bpthnd	cmwaiggzq005h01pgea2id16m	Osu	OSU	\N	t	2026-11-10 09:51:48.233	2026-11-10 09:51:48.233
cmwaigp9m005p01pg5fh5es3o	cmwaigp9j005n01pg632fuisl	Osu	OSU	\N	t	2026-11-10 09:51:58.954	2026-11-10 09:51:58.954
cmwaigr28005v01pg3asfcepf	cmwaigr27005t01pgr1k4pu3r	Osu	OSU	\N	t	2026-11-10 09:52:01.28	2026-11-10 09:52:01.28
cmwaigtkl006f01pg8zzo0q04	cmwaigtkk006d01pgpy03dx19	Osu	OSU	\N	t	2026-11-10 09:52:04.533	2026-11-10 09:52:04.533
cmwaigwjs006z01pghpv4rhtr	cmwaigwjq006x01pg31heybci	Osu	OSU	\N	t	2026-11-10 09:52:08.392	2026-11-10 09:52:08.392
cmwaih06h007z01pgvrpcis48	cmwaih06g007x01pgtkf9eupe	Osu	OSU	\N	t	2026-11-10 09:52:13.097	2026-11-10 09:52:13.097
cmwaih4nb009101pgqlblvox9	cmwaih4na008z01pgtj6ywcbb	Osu	OSU	\N	t	2026-11-10 09:52:18.888	2026-11-10 09:52:18.888
cmwaii4vw009701pg0it0f8b9	cmwaii4vf009501pgysq18mah	Osu	OSU	\N	t	2026-11-10 09:53:05.852	2026-11-10 09:53:05.852
cmwaii8rv009d01pg1j3r4mib	cmwaii8rt009b01pgpl4t7vwz	Osu	OSU	\N	t	2026-11-10 09:53:10.891	2026-11-10 09:53:10.891
cmwaiie7a009m01pgs4rncw81	cmwaiie78009k01pgof758lx9	Osu	OSU	\N	t	2026-11-10 09:53:17.926	2026-11-10 09:53:17.926
cmwaiigf7009s01pgk4k8vku0	cmwaiigf4009q01pg0ddqq9e9	Osu	OSU	\N	t	2026-11-10 09:53:20.803	2026-11-10 09:53:20.803
cmwaiijkl00a201pglp2vpgya	cmwaiijkj00a001pg4hdol3ie	Osu	OSU	\N	t	2026-11-10 09:53:24.885	2026-11-10 09:53:24.885
cmwaiimqy00af01pg7i56f32l	cmwaiimqw00ad01pg1n6dlk9s	Osu	OSU	\N	t	2026-11-10 09:53:29.002	2026-11-10 09:53:29.002
cmwaiip9t00az01pgd2aa0u01	cmwaiip9r00ax01pg9jg9qxop	Osu	OSU	\N	t	2026-11-10 09:53:32.273	2026-11-10 09:53:32.273
cmwaiisg900bj01pg1d4045iw	cmwaiisg700bh01pgby6qtij5	Osu	OSU	\N	t	2026-11-10 09:53:36.393	2026-11-10 09:53:36.393
cmwaiivwb00cj01pghjc96170	cmwaiivw800ch01pg4pk3hhtp	Osu	OSU	\N	t	2026-11-10 09:53:40.859	2026-11-10 09:53:40.859
cmwaiizv200dl01pg3rldulh1	cmwaiizuz00dj01pgk77t4oaa	Osu	OSU	\N	t	2026-11-10 09:53:45.998	2026-11-10 09:53:45.998
cmwaij53a00dr01pgvb86xhp3	cmwaij53600dp01pgmws0d5yr	Osu	OSU	\N	t	2026-11-10 09:53:52.774	2026-11-10 09:53:52.774
cmwaij8kv00dx01pgwx4dkp6v	cmwaij8kt00dv01pgmg2o0b2x	Osu	OSU	\N	t	2026-11-10 09:53:57.295	2026-11-10 09:53:57.295
cmwaije9f00e601pgcztymjio	cmwaije9d00e401pgpw9xrvrm	Osu	OSU	\N	t	2026-11-10 09:54:04.659	2026-11-10 09:54:04.659
cmwaijg7800ec01pg19qomv9z	cmwaijg7600ea01pgxa6gtkxz	Osu	OSU	\N	t	2026-11-10 09:54:07.172	2026-11-10 09:54:07.172
cmwaijiqx00ew01pgkbovfnh7	cmwaijiqo00eu01pg5eqghgte	Osu	OSU	\N	t	2026-11-10 09:54:10.473	2026-11-10 09:54:10.473
cmwaijl6w00fg01pgvmns9z98	cmwaijl6v00fe01pgzb587ypk	Osu	OSU	\N	t	2026-11-10 09:54:13.64	2026-11-10 09:54:13.64
cmwaijozh00gg01pg5vz62wuy	cmwaijozf00ge01pgp6xsvv6u	Osu	OSU	\N	t	2026-11-10 09:54:18.557	2026-11-10 09:54:18.557
cmwaijt0d00hi01pg5oa784yi	cmwaijt0b00hg01pg6knjdy1f	Osu	OSU	\N	t	2026-11-10 09:54:23.773	2026-11-10 09:54:23.773
\.


--
-- TOC entry 4276 (class 0 OID 25894)
-- Dependencies: 267
-- Data for Name: SubscriptionPackage; Type: TABLE DATA; Schema: public; Owner: saleserp_app
--

COPY public."SubscriptionPackage" (id, name, features, "maxStores", "maxStaff", "monthlyPrice", "annualPrice", "updatedAt", revision) FROM stdin;
growth	Growth	{pos,inventory,customers,suppliers,purchasing,reports}	3	10	\N	\N	2026-11-10 08:39:03.388	0
pro	Pro	{pos,inventory,customers,suppliers,purchasing,reports,promotions,giftCards}	\N	\N	\N	\N	2026-11-10 08:39:03.388	0
starter	Starter	{pos,inventory,customers}	1	2	\N	\N	2026-11-10 09:53:28.374	0
\.


--
-- TOC entry 4277 (class 0 OID 25911)
-- Dependencies: 268
-- Data for Name: SubscriptionPayment; Type: TABLE DATA; Schema: public; Owner: saleserp_app
--

COPY public."SubscriptionPayment" (id, "organizationId", "packageId", "packageName", "billingPeriod", amount, currency, reference, "paidOn", "createdAt", "recordedById", "voidedAt", "voidedById", "voidReason", "activatedAt", "activatedById") FROM stdin;
\.


--
-- TOC entry 4245 (class 0 OID 24980)
-- Dependencies: 236
-- Data for Name: Supplier; Type: TABLE DATA; Schema: public; Owner: saleserp_app
--

COPY public."Supplier" (id, "organizationId", "businessName", "contactName", email, phone, address, notes, "archivedAt", "createdAt", "updatedAt") FROM stdin;
cmwahr5zw001m01mkvus947gz	cmwahr4s0001h01mkysk1g2tj	E2E Wholesale Ltd	\N	\N	\N	\N	\N	\N	2026-11-10 09:32:07.58	2026-11-10 09:32:07.58
cmwahs9gn003h01mkjr93y2ws	cmwahs8au003c01mk3zdskrl9	E2E Wholesale Ltd	\N	\N	\N	\N	\N	\N	2026-11-10 09:32:58.727	2026-11-10 09:32:58.727
cmwahxhoh005j01mk5ruvzs4d	cmwahxgjq005e01mk1jh3ytrw	E2E Wholesale Ltd	\N	\N	\N	\N	\N	\N	2026-11-10 09:37:02.657	2026-11-10 09:37:02.657
cmwaigd40004k01pge8386o0w	cmwaigc75004f01pg3es7l5jl	E2E Wholesale Ltd	\N	\N	\N	\N	\N	\N	2026-11-10 09:51:43.2	2026-11-10 09:51:43.2
cmwaih13d008201pgm0xvmhnm	cmwaih06g007x01pgtkf9eupe	E2E Wholesale Ltd	\N	\N	\N	\N	\N	\N	2026-11-10 09:52:14.281	2026-11-10 09:52:14.281
cmwaiiwqs00cm01pgyas5stce	cmwaiivw800ch01pg4pk3hhtp	E2E Wholesale Ltd	\N	\N	\N	\N	\N	\N	2026-11-10 09:53:41.956	2026-11-10 09:53:41.956
cmwaijpw900gj01pg90vtiu8k	cmwaijozf00ge01pgp6xsvv6u	E2E Wholesale Ltd	\N	\N	\N	\N	\N	\N	2026-11-10 09:54:19.737	2026-11-10 09:54:19.737
\.


--
-- TOC entry 4257 (class 0 OID 25313)
-- Dependencies: 248
-- Data for Name: SupplierCreditNote; Type: TABLE DATA; Schema: public; Owner: saleserp_app
--

COPY public."SupplierCreditNote" (id, "organizationId", "storeId", "supplierInvoiceId", "createdById", "creditNoteNumber", amount, reason, "idempotencyKey", "issuedAt", "createdAt") FROM stdin;
\.


--
-- TOC entry 4269 (class 0 OID 25709)
-- Dependencies: 260
-- Data for Name: SupplierFollowUp; Type: TABLE DATA; Schema: public; Owner: saleserp_app
--

COPY public."SupplierFollowUp" (id, "organizationId", "storeId", "purchaseOrderId", "createdById", method, summary, "contactedAt", "followUpAt") FROM stdin;
\.


--
-- TOC entry 4255 (class 0 OID 25293)
-- Dependencies: 246
-- Data for Name: SupplierInvoice; Type: TABLE DATA; Schema: public; Owner: saleserp_app
--

COPY public."SupplierInvoice" (id, "organizationId", "storeId", "supplierId", "purchaseOrderId", "createdById", "invoiceNumber", amount, "invoiceDate", "dueDate", note, "createdAt") FROM stdin;
cmwahr6ut001z01mki7l4uwx8	cmwahr4s0001h01mkysk1g2tj	cmwahr4s2001j01mkw0h53qo7	cmwahr5zw001m01mkvus947gz	cmwahr6is001t01mk612nmr6c	cmwahr4rx001g01mky6l3xekq	INV-1794303124580-BUY-DESKTOP	160.00	2026-11-10 00:00:00	\N	\N	2026-11-10 09:32:08.693
cmwahsae8003u01mkxfw3qjv4	cmwahs8au003c01mk3zdskrl9	cmwahs8ay003e01mk81y69crt	cmwahs9gn003h01mkjr93y2ws	cmwahs9zg003o01mk6nh5id99	cmwahs8ar003b01mk1kxlbf91	INV-1794303175701-BUY-MOBILE	160.00	2026-11-10 00:00:00	\N	\N	2026-11-10 09:32:59.936
cmwahxijg005w01mkj64c4j98	cmwahxgjq005e01mk1jh3ytrw	cmwahxgjt005g01mk2foi7l07	cmwahxhoh005j01mk5ruvzs4d	cmwahxi7q005q01mk4fcciqqz	cmwahxgjo005d01mkcqo1kgsh	INV-1794303419701-BUY-DESKTOP	160.00	2026-11-10 00:00:00	\N	\N	2026-11-10 09:37:03.772
cmwaigehp004x01pg1h7e9wqa	cmwaigc75004f01pg3es7l5jl	cmwaigc77004h01pg05lcbt7g	cmwaigd40004k01pge8386o0w	cmwaigdyn004r01pgbhl9apeb	cmwaigc75004e01pgbcnzn5hg	INV-1794304301483-BUY-DESKTOP	160.00	2026-11-10 00:00:00	\N	\N	2026-11-10 09:51:44.99
cmwaih1xe008f01pgphdeqls7	cmwaih06g007x01pgtkf9eupe	cmwaih06h007z01pgvrpcis48	cmwaih13d008201pgm0xvmhnm	cmwaih1kz008901pg3hvkacy7	cmwaih06f007w01pgeobpuo9b	INV-1794304332563-BUY-MOBILE	160.00	2026-11-10 00:00:00	\N	\N	2026-11-10 09:52:15.362
cmwaiixnj00cz01pgp91b46i3	cmwaiivw800ch01pg4pk3hhtp	cmwaiivwb00cj01pghjc96170	cmwaiiwqs00cm01pgyas5stce	cmwaiix9100ct01pgz5iyxfal	cmwaiivw700cg01pgsiq6fmws	INV-1794304420307-BUY-DESKTOP	160.00	2026-11-10 00:00:00	\N	\N	2026-11-10 09:53:43.135
cmwaijqp100gw01pgpzp7ff75	cmwaijozf00ge01pgp6xsvv6u	cmwaijozh00gg01pg5vz62wuy	cmwaijpw900gj01pg90vtiu8k	cmwaijqdv00gq01pglav38ny5	cmwaijoze00gd01pgl3zl1j13	INV-1794304458022-BUY-MOBILE	160.00	2026-11-10 00:00:00	\N	\N	2026-11-10 09:54:20.773
\.


--
-- TOC entry 4256 (class 0 OID 25303)
-- Dependencies: 247
-- Data for Name: SupplierInvoicePayment; Type: TABLE DATA; Schema: public; Owner: saleserp_app
--

COPY public."SupplierInvoicePayment" (id, "organizationId", "storeId", "supplierInvoiceId", "createdById", amount, method, reference, note, "idempotencyKey", "paidAt", "createdAt") FROM stdin;
\.


--
-- TOC entry 4249 (class 0 OID 25095)
-- Dependencies: 240
-- Data for Name: SupplierReturn; Type: TABLE DATA; Schema: public; Owner: saleserp_app
--

COPY public."SupplierReturn" (id, "organizationId", "storeId", "purchaseOrderId", "createdById", reason, "createdAt") FROM stdin;
cmwahxinz005y01mk6706qxwb	cmwahxgjq005e01mk1jh3ytrw	cmwahxgjt005g01mk2foi7l07	cmwahxi7q005q01mk4fcciqqz	cmwahxgjo005d01mkcqo1kgsh	E2E damaged supplier stock	2026-11-10 09:37:03.935
cmwaigepw004z01pgw9n0vigq	cmwaigc75004f01pg3es7l5jl	cmwaigc77004h01pg05lcbt7g	cmwaigdyn004r01pgbhl9apeb	cmwaigc75004e01pgbcnzn5hg	E2E damaged supplier stock	2026-11-10 09:51:45.284
cmwaih22y008h01pgylsadvti	cmwaih06g007x01pgtkf9eupe	cmwaih06h007z01pgvrpcis48	cmwaih1kz008901pg3hvkacy7	cmwaih06f007w01pgeobpuo9b	E2E damaged supplier stock	2026-11-10 09:52:15.562
cmwaiixt300d101pgrx13pysn	cmwaiivw800ch01pg4pk3hhtp	cmwaiivwb00cj01pghjc96170	cmwaiix9100ct01pgz5iyxfal	cmwaiivw700cg01pgsiq6fmws	E2E damaged supplier stock	2026-11-10 09:53:43.335
cmwaijqub00gy01pgb4dxm5cu	cmwaijozf00ge01pgp6xsvv6u	cmwaijozh00gg01pg5vz62wuy	cmwaijqdv00gq01pglav38ny5	cmwaijoze00gd01pgl3zl1j13	E2E damaged supplier stock	2026-11-10 09:54:20.963
\.


--
-- TOC entry 4250 (class 0 OID 25103)
-- Dependencies: 241
-- Data for Name: SupplierReturnItem; Type: TABLE DATA; Schema: public; Owner: saleserp_app
--

COPY public."SupplierReturnItem" (id, "supplierReturnId", "purchaseOrderItemId", quantity, "unitCost") FROM stdin;
cmwahxio1005z01mkmgt2xdrp	cmwahxinz005y01mk6706qxwb	cmwahxi7s005r01mkank0vmcq	1	8.00
cmwaigepy005001pg9gysucnr	cmwaigepw004z01pgw9n0vigq	cmwaigdyq004s01pg6bn05zwb	1	8.00
cmwaih22z008i01pgb88nynby	cmwaih22y008h01pgylsadvti	cmwaih1kz008a01pg3v0opnld	1	8.00
cmwaiixt400d201pgcti517vb	cmwaiixt300d101pgrx13pysn	cmwaiix9200cu01pg2mdebxu4	1	8.00
cmwaijquc00gz01pgm18xefg1	cmwaijqub00gy01pgb4dxm5cu	cmwaijqdw00gr01pgcsbfjyeq	1	8.00
\.


--
-- TOC entry 4272 (class 0 OID 25829)
-- Dependencies: 263
-- Data for Name: TaxRateSetting; Type: TABLE DATA; Schema: public; Owner: saleserp_app
--

COPY public."TaxRateSetting" (id, "organizationId", component, rate, "effectiveFrom", "createdById", "createdAt") FROM stdin;
\.


--
-- TOC entry 4229 (class 0 OID 24673)
-- Dependencies: 220
-- Data for Name: User; Type: TABLE DATA; Schema: public; Owner: saleserp_app
--

COPY public."User" (id, name, email, "emailVerified", image, "passwordHash", "createdAt", "updatedAt", "sessionVersion") FROM stdin;
cmwafxmh3000001mkud36fsec	E2E Owner	e2e-1794300068577-desktop@example.com	\N	\N	$2b$12$6qyT/iEEnMpGk42iHtSDA.qMEnS0m6tm0aUNDUnoW0kFLp1HF.4dy	2026-11-10 08:41:09.639	2026-11-10 08:41:09.639	0
cmwahq7x1000601mkrnnbiopi	E2E Owner	e2e-1794303081300-pos-desktop@example.com	\N	\N	$2b$12$/n8TXZOFMYDU.Ku9XIv0kejzjGvoNx/HW9mYzd5atZwQJC2hk8B8y	2026-11-10 09:31:23.413	2026-11-10 09:31:23.413	0
cmwahqbdc000q01mkwmkux8uf	E2E Owner	e2e-1794303087244-offline-desktop@example.com	\N	\N	$2b$12$yq1VBwqeovFforudDbjATO2tn8K6Dq6F86kYFv7piUrh7A1kLM8Ze	2026-11-10 09:31:27.888	2026-11-10 09:31:27.888	0
cmwahqfsr001301mk4m1ybsl1	E2E Owner	e2e-1794303092734-retail-desktop@example.com	\N	\N	$2b$12$ZL4Kl1LMUWLN8EoVwwHgnO2JIUru6HKyDOUguDdhdEYp1vmxAotzG	2026-11-10 09:31:33.627	2026-11-10 09:31:33.627	0
cmwahr4rx001g01mky6l3xekq	E2E Owner	e2e-1794303124580-buy-desktop@example.com	\N	\N	$2b$12$WJq2lgGLWwr5ljKSjFDfYe4WZJjyPv4JC1mhBhhSYs7zVsHxHTZyC	2026-11-10 09:32:05.997	2026-11-10 09:32:05.997	0
cmwahrdg9002101mkeapg6xha	E2E Owner	e2e-1794303136295-pos-mobile@example.com	\N	\N	$2b$12$Ef/rLF87U0AdDWOpSCOaWOQjny8.w0ADexhoqbIZj7KBU.ccecRh2	2026-11-10 09:32:17.241	2026-11-10 09:32:17.241	0
cmwahrfxu002l01mk0wtk9j4g	E2E Owner	e2e-1794303139944-offline-mobile@example.com	\N	\N	$2b$12$phfIr.TI7LSlVvc2ECr/fu0NiOAi6enpy.2Clme0kOGf6o5EJoUCO	2026-11-10 09:32:20.466	2026-11-10 09:32:20.466	0
cmwahrjus002y01mkaona9cfq	E2E Owner	e2e-1794303144044-retail-mobile@example.com	\N	\N	$2b$12$b6L4S6g0vx8z7U8kxxRRSODimrGAD7YE7myNiCM0Tg9BqNWyu8XO2	2026-11-10 09:32:25.54	2026-11-10 09:32:25.54	0
cmwahs8ar003b01mk1kxlbf91	E2E Owner	e2e-1794303175701-buy-mobile@example.com	\N	\N	$2b$12$yB5wUblDbZYsCfrg7b6N.Ofn.Sv8BqHBP9NFA3Tg367uve8.xBR3S	2026-11-10 09:32:57.219	2026-11-10 09:32:57.219	0
pg_dump: processing data for table "public.VerificationToken"
cmwahwlgo003w01mkm1jx2z3b	E2E Owner	e2e-1794303379078-pos-desktop@example.com	\N	\N	$2b$12$A4HD5NBPVwWh7Wyf10pb9uoooFY5aZTpitVQxEAqmZ2wmAS9kN5oa	2026-11-10 09:36:20.904	2026-11-10 09:36:20.904	0
cmwahwoqx004g01mk927j3e0z	E2E Owner	e2e-1794303384477-offline-desktop@example.com	\N	\N	$2b$12$LWjQZaHDOTl2TwjEGfMyo.scHuCk1alJudnDhJTgihH6jgq3PfWga	2026-11-10 09:36:25.161	2026-11-10 09:36:25.161	0
cmwahwr8y005001mk881edqoj	E2E Owner	e2e-1794303387886-retail-desktop@example.com	\N	\N	$2b$12$g9AbxFImMjzDmWMB25yJseJ4V7FKcjcp8n5AZOnu27EFdQEx5nEs.	2026-11-10 09:36:28.402	2026-11-10 09:36:28.402	0
cmwahxgjo005d01mkcqo1kgsh	E2E Owner	e2e-1794303419701-buy-desktop@example.com	\N	\N	$2b$12$H4axwCMW/bwTnxolSpqueucAx96WupKVFxu7zyxdrlFbDxYcIZ7bC	2026-11-10 09:37:01.188	2026-11-10 09:37:01.188	0
cmwaibfon000001pggm05pspr	E2E Owner	e2e-1794304071149-pos-desktop@example.com	\N	\N	$2b$12$JaK6lfn6k5Mqh.id17M3q.an/HcpWXM6hg9m8K885LSaysAngVlfG	2026-11-10 09:47:53.255	2026-11-10 09:47:53.255	0
cmwaibjcb000k01pgp9w783uc	E2E Owner	e2e-1794304077271-offline-desktop@example.com	\N	\N	$2b$12$LZDAqbWPNBCxbd0RZRdDHukJMj.z5uOD9zzwDppxq0UOodOT4yJe6	2026-11-10 09:47:57.995	2026-11-10 09:47:57.995	0
cmwaiblvd001401pgwto8faaw	E2E Owner	e2e-1794304080732-retail-desktop@example.com	\N	\N	$2b$12$useGhYdeSW97aXq0RnLYdugSZQ5yuTW9xFG/kQ7l8uSb2L6GigcUu	2026-11-10 09:48:01.273	2026-11-10 09:48:01.273	0
cmwaig0mz002401pgratae0tt	E2E Owner	e2e-1794304286492-desktop@example.com	\N	\N	$2b$12$sl5nVBQVpKG1iJIu3lzVGuW7UB/A9QdbE6lYYK.5rKzJ3VcWn6Mhi	2026-11-10 09:51:27.035	2026-11-10 09:51:27.035	0
cmwaig359002a01pgt2arwo9p	E2E Owner	e2e-1794304289482-pos-desktop@example.com	\N	\N	$2b$12$9hHIn/eJehYDfQy9DtYiVemIiXWcESibrFSQMBVyLwh.YLe9ZYCIu	2026-11-10 09:51:30.285	2026-11-10 09:51:30.285	0
cmwaig5mn002u01pg6zf6i1ej	E2E Owner	e2e-1794304292963-offline-desktop@example.com	\N	\N	$2b$12$i1Rt3jhqxXf6HFWRbgEE2eHuTrQTKoxA4a2w8TuQ6u0Pw6fPW.vq.	2026-11-10 09:51:33.503	2026-11-10 09:51:33.503	0
cmwaig8om003e01pguo7m647g	E2E Owner	e2e-1794304296645-retail-desktop@example.com	\N	\N	$2b$12$G2a1XjBgp.MxVh0k0HWBteggOAOQOQTrK.WTFU3CYIgVLVUdnh51m	2026-11-10 09:51:37.462	2026-11-10 09:51:37.462	0
cmwaigc75004e01pgbcnzn5hg	E2E Owner	e2e-1794304301483-buy-desktop@example.com	\N	\N	$2b$12$zfCBZ4ZApKvsSiPXxLathe/xowO6LoUR9ptxb33xLEMhmdHJVb4Yi	2026-11-10 09:51:42.017	2026-11-10 09:51:42.017	0
cmwaiggzp005g01pg93k2qd59	E2E Owner	e2e-1794304307255-smoke-desktop@example.com	\N	\N	$2b$12$jPD2o4EXz37JxYOB7qXqZOkuIfYYZ7sLIOyvAM4wkQd0H2jeilMl6	2026-11-10 09:51:48.229	2026-11-10 09:51:48.229	0
cmwaigp9h005m01pgtgz4jssm	E2E Owner	e2e-1794304317603-mobile@example.com	\N	\N	$2b$12$TJ7B3Ff2b6cc2CTVzucLBuDONJDKCjcxy6rr8AlxAHbGWX.OaQVPi	2026-11-10 09:51:58.949	2026-11-10 09:51:58.949	0
cmwaigr26005s01pgashbo3u9	E2E Owner	e2e-1794304320709-pos-mobile@example.com	\N	\N	$2b$12$IaSVg7bgXu1SR63doL/o1e5Aa0v3BmEYHK8IZMTdnwEDCjDukWTpy	2026-11-10 09:52:01.278	2026-11-10 09:52:01.278	0
cmwaigtkj006c01pg58sv6ldj	E2E Owner	e2e-1794304324001-offline-mobile@example.com	\N	\N	$2b$12$ozE6OSbEtpJBUJ2BeGAWPOh3SljVriig.66ok7Q9ykQhco.OhL/VO	2026-11-10 09:52:04.531	2026-11-10 09:52:04.531	0
cmwaigwjp006w01pg975n2vhw	E2E Owner	e2e-1794304327770-retail-mobile@example.com	\N	\N	$2b$12$gv2eqw3OH6vr6jy.MW56nuy6y7gfE4zR7gCcIc7HfM/..A4Fh6FHy	2026-11-10 09:52:08.389	2026-11-10 09:52:08.389	0
cmwaih06f007w01pgeobpuo9b	E2E Owner	e2e-1794304332563-buy-mobile@example.com	\N	\N	$2b$12$h0YmmFZ.7EFdHcKFVOZZJOeS0ZeMw.2eUfnaH/QgqMYX.9RRO3FEO	2026-11-10 09:52:13.095	2026-11-10 09:52:13.095	0
cmwaih4n9008y01pgja1k4yqr	E2E Owner	e2e-1794304338226-smoke-mobile@example.com	\N	\N	$2b$12$ZFdaMeO8niGHWrdb6KZBhehr8cbpLroaG48d/n/fvCRlQagLNFv8i	2026-11-10 09:52:18.885	2026-11-10 09:52:18.885	0
cmwaii4v6009401pg1oyuo48i	E2E Owner	e2e-reset-desktop-1794304383668@example.com	\N	\N	$2b$12$baPFdLP3SwPGs9ThHgG0eOF5Gf8InzlxWPZnZt2wQDHZBp4MWD7r.	2026-11-10 09:53:05.826	2026-11-10 09:53:07.013	1
cmwaii8rs009a01pg738okhyp	E2E Owner	e2e-invite-desktop-1794304383668@example.com	\N	\N	$2b$12$MxwxkzUiFTda21.fz/euB.0c6dZDX14RL5lVgPaPbJvQI5MWqbL3S	2026-11-10 09:53:10.888	2026-11-10 09:53:10.888	0
cmwaii9iq009g01pgnigl2hpo	E2E Cashier	e2e-employee-invite-desktop-1794304383668@example.com	2026-11-10 09:53:11.858	\N	$2b$12$hWrJHESzTln4XyL4zDWU9e9Sw9Xt7b/zxoQbhT9AXBbbGIj/5jDsa	2026-11-10 09:53:11.858	2026-11-10 09:53:11.858	0
cmwaiie78009j01pg9tv8e0aj	E2E Owner	e2e-1794304397363-desktop@example.com	\N	\N	$2b$12$vW/Fi/C7LFMzWLHbXAFk8eMmAe20CL8RWj2e.e5/nIyGqDhab1X.O	2026-11-10 09:53:17.924	2026-11-10 09:53:17.924	0
cmwaiigf2009p01pgqifok7eg	E2E Owner	e2e-trial-1794304399727@example.com	\N	\N	$2b$12$q5jfBeauWpUpklG4cHF03eObCy5Dv8xKEEdzQMOTPjLo2ukh8AqWW	2026-11-10 09:53:20.798	2026-11-10 09:53:20.798	0
cmwaiijki009z01pgkt6iaqfc	E2E Owner	e2e-paid-1794304399727@example.com	\N	\N	$2b$12$Ov43Jcw.QRXWW5a15jxJnOK/GbfOq4Rn7vfoOY2Vk81l84PYfdhNm	2026-11-10 09:53:24.882	2026-11-10 09:53:24.882	0
cmwaiimqv00ac01pgyget1wg9	E2E Owner	e2e-1794304408459-pos-desktop@example.com	\N	\N	$2b$12$LjDutwSc3K5W/NYwzoNIuuxCyr.CfnvC7/e79ClC7kC4sO4eF8vfO	2026-11-10 09:53:28.999	2026-11-10 09:53:28.999	0
cmwaiip9q00aw01pghcj9zt31	E2E Owner	e2e-1794304411732-offline-desktop@example.com	\N	\N	$2b$12$SsxlKBn.JvaBS6aXAFTOJOoG5886l/uS7nVSaDlzQDOLqoJvj7Zdy	2026-11-10 09:53:32.27	2026-11-10 09:53:32.27	0
cmwaiisg500bg01pgi1qtrtwt	E2E Owner	e2e-1794304415087-retail-desktop@example.com	\N	\N	$2b$12$fnFwYoY2KutkfDkVGsmRXeNENJRZzHeG77uKqLvx6YmXeHNiUHZky	2026-11-10 09:53:36.389	2026-11-10 09:53:36.389	0
cmwaiivw700cg01pgsiq6fmws	E2E Owner	e2e-1794304420307-buy-desktop@example.com	\N	\N	$2b$12$oNGZoX5s1h65FC4k32Yqh.aJB4kTnXcLOrIq6O7G4SJyUy/7WYMPq	2026-11-10 09:53:40.855	2026-11-10 09:53:40.855	0
cmwaiizux00di01pgspz0lfb1	E2E Owner	e2e-1794304424971-smoke-desktop@example.com	\N	\N	$2b$12$.IAZWwxPQ9zYxbrgNLjVYOMFTQIzgaugbco33BHm10CThOrLSn5NO	2026-11-10 09:53:45.993	2026-11-10 09:53:45.993	0
cmwaij53400do01pgdm8wieow	E2E Owner	e2e-reset-mobile-1794304431145@example.com	\N	\N	$2b$12$sXKxxQcDUHLpwzdU7Mx.HuCYwyIoKFcI1cqQPbPIJD8a9V10ODmvm	2026-11-10 09:53:52.768	2026-11-10 09:53:53.841	1
cmwaij8ks00du01pgrokqjgq9	E2E Owner	e2e-invite-mobile-1794304431145@example.com	\N	\N	$2b$12$oCKzx3n6ZqCwCDcHN40z0.O9iFlEEoq0thtZRzH4j61/yZxOS0xNm	2026-11-10 09:53:57.292	2026-11-10 09:53:57.292	0
cmwaij9ba00e001pgjjmys2vq	E2E Cashier	e2e-employee-invite-mobile-1794304431145@example.com	2026-11-10 09:53:58.246	\N	$2b$12$BXKJmdCm9rHilcxu2yQ9K.zHj/xSPaLz9DxKWTWgRncimj.uOSKi6	2026-11-10 09:53:58.246	2026-11-10 09:53:58.246	0
cmwaije9c00e301pgxkh1usbr	E2E Owner	e2e-1794304443586-mobile@example.com	\N	\N	$2b$12$VatdFJZp7i/YhnQ8LIETM.JII3pW5ucuobEyF8Qy9QJ7IP0pi6Vm2	2026-11-10 09:54:04.656	2026-11-10 09:54:04.656	0
cmwaijg7600e901pglm79xjh3	E2E Owner	e2e-1794304446574-pos-mobile@example.com	\N	\N	$2b$12$4KHuBFFj1oZZIaFmVdWNmuI9i2t7.p833Nzgci2rCP.ziFnrzq.Kq	2026-11-10 09:54:07.17	2026-11-10 09:54:07.17	0
pg_dump: dumping contents of table "public.VerificationToken"
pg_dump: processing data for table "public._prisma_migrations"
pg_dump: dumping contents of table "public._prisma_migrations"
pg_dump: creating CONSTRAINT "public.Account Account_pkey"
pg_dump: creating CONSTRAINT "public.AuditLog AuditLog_pkey"
pg_dump: creating CONSTRAINT "public.AuthToken AuthToken_pkey"
pg_dump: creating CONSTRAINT "public.Category Category_pkey"
pg_dump: creating CONSTRAINT "public.CustomerLoyaltyTransaction CustomerLoyaltyTransaction_pkey"
pg_dump: creating CONSTRAINT "public.Customer Customer_pkey"
pg_dump: creating CONSTRAINT "public.EmployeeInvitation EmployeeInvitation_pkey"
pg_dump: creating CONSTRAINT "public.GiftCardTransaction GiftCardTransaction_pkey"
pg_dump: creating CONSTRAINT "public.GiftCard GiftCard_pkey"
pg_dump: creating CONSTRAINT "public.InAppNotification InAppNotification_pkey"
pg_dump: creating CONSTRAINT "public.InventoryLevel InventoryLevel_pkey"
pg_dump: creating CONSTRAINT "public.InventoryMovement InventoryMovement_pkey"
pg_dump: creating CONSTRAINT "public.InventoryReservation InventoryReservation_pkey"
pg_dump: creating CONSTRAINT "public.OrderItem OrderItem_pkey"
pg_dump: creating CONSTRAINT "public.Order Order_pkey"
pg_dump: creating CONSTRAINT "public.OrganizationMembership OrganizationMembership_pkey"
pg_dump: creating CONSTRAINT "public.OrganizationStoreAssignment OrganizationStoreAssignment_pkey"
pg_dump: creating CONSTRAINT "public.OrganizationSubscription OrganizationSubscription_pkey"
pg_dump: creating CONSTRAINT "public.Organization Organization_pkey"
pg_dump: creating CONSTRAINT "public.Payment Payment_pkey"
pg_dump: creating CONSTRAINT "public.PlatformAdmin PlatformAdmin_pkey"
pg_dump: creating CONSTRAINT "public.PlatformAuditEvent PlatformAuditEvent_pkey"
pg_dump: creating CONSTRAINT "public.PosRegisterAssignment PosRegisterAssignment_pkey"
pg_dump: creating CONSTRAINT "public.PosRegister PosRegister_pkey"
pg_dump: creating CONSTRAINT "public.ProductOption ProductOption_pkey"
pg_dump: creating CONSTRAINT "public.ProductVariantOption ProductVariantOption_pkey"
pg_dump: creating CONSTRAINT "public.ProductVariant ProductVariant_pkey"
cmwaijiqi00et01pggdygfbi5	E2E Owner	e2e-1794304449373-offline-mobile@example.com	\N	\N	$2b$12$CCEVGK52cfGLHk/qZlnsPuF6Gn7ZrK.sZzh9ZzmWrTPgGkixKiiMm	2026-11-10 09:54:10.459	2026-11-10 09:54:10.459	0
cmwaijl6u00fd01pg1p105tfj	E2E Owner	e2e-1794304453120-retail-mobile@example.com	\N	\N	$2b$12$2ePCladWs3LB5zh1TAxgMe9pPwm17OTSGdx601tMrZc9196Wd.R3m	2026-11-10 09:54:13.638	2026-11-10 09:54:13.638	0
cmwaijoze00gd01pgl3zl1j13	E2E Owner	e2e-1794304458022-buy-mobile@example.com	\N	\N	$2b$12$ERChikUPV5f8JASkImXi6ucNbezqogKBZkkBi7c2rKLqcSiUTzU3G	2026-11-10 09:54:18.554	2026-11-10 09:54:18.554	0
cmwaijt0a00hf01pgeg5boofs	E2E Owner	e2e-1794304462590-smoke-mobile@example.com	\N	\N	$2b$12$y/leIWm/e0dxCdvroBjoUehGEW2uA3.2mCAB8ThPLHA.vsAJ1mY7K	2026-11-10 09:54:23.77	2026-11-10 09:54:23.77	0
\.


--
-- TOC entry 4244 (class 0 OID 24801)
-- Dependencies: 235
-- Data for Name: VerificationToken; Type: TABLE DATA; Schema: public; Owner: saleserp_app
--

COPY public."VerificationToken" (identifier, token, expires) FROM stdin;
\.


--
-- TOC entry 4227 (class 0 OID 24577)
-- Dependencies: 218
-- Data for Name: _prisma_migrations; Type: TABLE DATA; Schema: public; Owner: saleserp_app
--

COPY public._prisma_migrations (id, checksum, finished_at, migration_name, logs, rolled_back_at, started_at, applied_steps_count) FROM stdin;
7fee19a4-dc69-4247-9506-5c3772480764	170a0ba30bf9513bdd9b7da44ee2ab60b010cdfb6b160a5de89aa9705b565cf8	2026-11-10 08:39:03.354582+00	20261106020000_ghana_tax_components	\N	\N	2026-11-10 08:39:03.335329+00	1
2bb0170e-e1f6-4611-80a8-bf40ef72997b	bbde8b4b3994c04b3f15846ba2b03c83812f3b7c4ed5c79c67515c129259cdf1	\N	20261105000000_initial	A migration failed to apply. New migrations cannot be applied before the error is recovered from. Read more about how to resolve migration issues in a production database: https://pris.ly/d/migrate-resolve\n\nMigration name: 20261105000000_initial\n\nDatabase error code: 42501\n\nDatabase error:\nERROR: permission denied for database saleserp\n\nDbError { severity: "ERROR", parsed_severity: Some(Error), code: SqlState(E42501), message: "permission denied for database saleserp", detail: None, hint: None, position: None, where_: None, schema: None, table: None, column: None, datatype: None, constraint: None, file: Some("aclchk.c"), line: Some(2843), routine: Some("aclcheck_error") }\n\n   0: sql_schema_connector::apply_migration::apply_script\n           with migration_name="20261105000000_initial"\n             at schema-engine/connectors/sql-schema-connector/src/apply_migration.rs:113\n   1: schema_commands::commands::apply_migrations::Applying migration\n           with migration_name="20261105000000_initial"\n             at schema-engine/commands/src/commands/apply_migrations.rs:95\n   2: schema_core::state::ApplyMigrations\n             at schema-engine/core/src/state.rs:255	2026-11-10 08:38:59.502766+00	2026-11-10 08:37:58.819331+00	0
0c37fc6b-6f5f-4b0a-ad15-73b78bdf0a02	6689c8896956e2983af9d1500735b06c9335c741bd0d736bcadd9210feeb538b	2026-11-10 08:39:03.007908+00	20261105140000_register_shifts	\N	\N	2026-11-10 08:39:02.990627+00	1
11a9528a-d979-49d5-99f0-c3b56c3f1650	bbde8b4b3994c04b3f15846ba2b03c83812f3b7c4ed5c79c67515c129259cdf1	2026-11-10 08:39:02.872789+00	20261105000000_initial	\N	\N	2026-11-10 08:39:02.75007+00	1
f2fa118e-e862-4f2f-b38a-9f5903e7d60b	87ed1660cf4d396730e8df2722314c861f06b7a740c63ec5765035a7800a894c	2026-11-10 08:39:02.885548+00	20261105063000_tenant_scoped_variant_sku	\N	\N	2026-11-10 08:39:02.873831+00	1
543ce005-ddfa-4ccc-beb0-f1ba6a9969bc	387453c83b1d6c07416382e68335a6708769d01743cde71780290bbd940edb51	2026-11-10 08:39:03.194566+00	20261105220000_scheduled_promotions	\N	\N	2026-11-10 08:39:03.189269+00	1
20a20062-ba50-4d43-99b6-a606086659b1	28fef30f1a3f3b60ac09fcad4836ee7ad5a0dba8b257da01c8863660256c8b70	2026-11-10 08:39:02.896559+00	20261105070000_enforce_product_tenant_relation	\N	\N	2026-11-10 08:39:02.886689+00	1
7405efdc-ab3d-45a8-9d2e-4a3bfcee0cfc	d3806b4395527fb189f88ea3e2feaedbd07230b3d3a0cff971d5626ae0de1965	2026-11-10 08:39:03.052113+00	20261105150000_pos_checkout	\N	\N	2026-11-10 08:39:03.00935+00	1
284408fd-c7d6-4155-9175-878bf3874587	f7f7c8a382803e9bde81a01c5dec7da74ee813ad5f92d97dbd4e22336f21235d	2026-11-10 08:39:02.90372+00	20261105080000_customer_deactivation	\N	\N	2026-11-10 08:39:02.898004+00	1
f04a9ba2-2ecd-40f7-8c52-a0692e5f2857	b0511c0f4ce2236c0ac1276b5145a19d79f51d3c3241624f60cc45e3e920a5c0	2026-11-10 08:39:02.918553+00	20261105090000_supplier_directory	\N	\N	2026-11-10 08:39:02.905107+00	1
0c72ac9e-3587-43fa-8963-a84a3e7053f3	f798650716c94cd042d41309f29424de0eec864669f1b34e6f2484364c39e2e9	2026-11-10 08:39:02.944954+00	20261105100000_purchase_orders	\N	\N	2026-11-10 08:39:02.91976+00	1
d7c33d1d-4a4b-4696-92a2-ae287ea017ba	8dac5a85de8b5914729a326422a4ab09b5122a2b1a96ed24aace386f1f706055	2026-11-10 08:39:03.094552+00	20261105160000_supplier_invoice_reconciliation	\N	\N	2026-11-10 08:39:03.05335+00	1
6f53399b-9e61-490f-aa86-6cf9ee22de3d	5bc4240791fe2af42cd812648d29d7a3ebaf4cf4361894246d44164afd125d6c	2026-11-10 08:39:02.965062+00	20261105120000_stock_transfers	\N	\N	2026-11-10 08:39:02.946648+00	1
87fffa26-7201-490b-9172-3e07d91b9aa6	2f26f69f85b5560193e4bc09e73b0a8097ef9af4f33a04b1835d591bf06462b3	2026-11-10 08:39:02.989468+00	20261105130000_supplier_returns	\N	\N	2026-11-10 08:39:02.966298+00	1
6d9e03c9-053e-41ed-9309-873192d9823b	32f4e772f78db8d4bdf856711db34a0d2ce6aa42b563e7f863c8cbcf99113356	2026-11-10 08:39:03.285971+00	20261105270000_supplier_followups	\N	\N	2026-11-10 08:39:03.271628+00	1
7951edc7-59b5-4cb9-b291-6a6f0e7e0016	e64e60dda00f2bdc196f61af9a975e7fbccfe7d1af7c0b36ac2dfd5e1b7102df	2026-11-10 08:39:03.108639+00	20261105170000_store_employee_assignments	\N	\N	2026-11-10 08:39:03.095591+00	1
1016605e-a57b-420d-b010-460af31b4f72	f70456b654d7756a8e5d76a90557eb937b8fe08e110832baa26b4f4621db7de7	2026-11-10 08:39:03.219763+00	20261105230000_customer_loyalty_points	\N	\N	2026-11-10 08:39:03.196274+00	1
de113e9a-26a4-4a4b-a185-acb032ed853c	a76fc416ad70da4f22c0d0234893ca8b0bc335fb370c9c9c6ecf04569d6d756e	2026-11-10 08:39:03.123906+00	20261105180000_inventory_reservations	\N	\N	2026-11-10 08:39:03.109796+00	1
6c494bf1-621f-4ab0-9ee8-56f1fd9788e7	ad2a58a9aa252e608a514574ed9b8249fa3153139df85455168e0be9758a239f	2026-11-10 08:39:03.152671+00	20261105190000_pos_registers	\N	\N	2026-11-10 08:39:03.125139+00	1
7d7d7453-c41e-4bfa-8628-b96e8c0916f7	57a3d0f2290a434841b4dbee14ab3e35d0fd6cef4b64493b9db794f8b40bb64a	2026-11-10 08:39:03.170696+00	20261105200000_product_option_attributes	\N	\N	2026-11-10 08:39:03.153682+00	1
402c604f-b887-41ce-b5b3-306d929224b5	6216df480055bb6c6d72414906ac012291036519e6c1250c1d92966419876f8c	2026-11-10 08:39:03.247031+00	20261105240000_stored_value_gift_cards	\N	\N	2026-11-10 08:39:03.220904+00	1
ed61e497-a145-4b7f-83c6-c2ef12266dee	a2f319ceb22e4cf110a0f96738813b938cd3b459382a38b012f1849504d26c0a	2026-11-10 08:39:03.188189+00	20261105210000_pos_promotions	\N	\N	2026-11-10 08:39:03.172008+00	1
c9ed76b4-0b54-4e38-9b42-1c68c449eca0	8b40670b5067cd3acd6b4a61458444b9b780c66d916b33594e62bd870d421683	2026-11-10 08:39:03.30425+00	20261105300000_gift_card_transaction_export_index	\N	\N	2026-11-10 08:39:03.299789+00	1
ccabe286-31d6-4fa7-b829-6fabe0aaf5bb	03f8896c629300e8aaeeb28d3c71ddbaf0175651455a94999008b9678dcc4f0a	2026-11-10 08:39:03.256232+00	20261105250000_gift_card_invariants	\N	\N	2026-11-10 08:39:03.24802+00	1
e280a3ef-4e28-4a90-ad8c-0e5869c7b31a	1059cb839bf36d75e50b5421327432557eaf2588f55393b81064674c163bef5f	2026-11-10 08:39:03.292229+00	20261105280000_supplier_followup_reminders	\N	\N	2026-11-10 08:39:03.286973+00	1
286af070-e6dc-40a1-98ca-014b376efb6e	0bb4f73884079f71972148fb054d6d55f5f39692fa9a4bd8c8df2b0956f1c55b	2026-11-10 08:39:03.270278+00	20261105260000_product_scoped_promotions	\N	\N	2026-11-10 08:39:03.257411+00	1
3a9d9a53-73f0-43eb-b869-3212d6c39446	475f4757d3d1b2a0008d7a7b063d5ce5c5e6d76c225312ff6c1c43947479a709	2026-11-10 08:39:03.298627+00	20261105290000_audit_history_action_index	\N	\N	2026-11-10 08:39:03.293505+00	1
e77c8fa9-ff23-4eb1-a67d-3dfd673987a8	3a87c746fd4fb6411b21bff1271e402f1c59706a9c82a0cda3d0fd733bf1c430	2026-11-10 08:39:03.333627+00	20261106010000_notifications	\N	\N	2026-11-10 08:39:03.319051+00	1
2dba6b66-d452-4c74-addc-ba8aa042ab5d	89ada8a7b86fdd6c8f49334cdd1439d5d5ef0e16a02dbe9bf5667d9c8ced2289	2026-11-10 08:39:03.317976+00	20261106000000_password_recovery	\N	\N	2026-11-10 08:39:03.305509+00	1
11c79300-7201-46ab-8102-e6945d7e09c3	a282b437940cfaf93f9c7085e0741e40cad4d50ee9c1e782aa3b8bc3fac3a3a3	2026-11-10 08:39:03.367825+00	20261106030000_employee_invitations	\N	\N	2026-11-10 08:39:03.355616+00	1
e7ffb9e9-cb2b-4991-8b54-ac9461a6ab93	2a27adee9eef167134c38ab642033449ab3b4f76d3795288bda833a34daf0fce	2026-11-10 08:39:03.381616+00	20261107000000_platform_admin	\N	\N	2026-11-10 08:39:03.368873+00	1
1bbbb8b4-6bce-4f6d-9c60-eb3eedc2aa2c	f7e0ece6e074f54edf0bf07b5882d07b0e8e280b9fc34e1f31897e290462beaa	2026-11-10 08:39:03.390326+00	20261109000000_subscription_packages	\N	\N	2026-11-10 08:39:03.382724+00	1
933b0a11-40bb-4557-925b-d4aeea7ece5a	22b26098593a1fb88e56648ee483194d6dbb4f438a86d2e0e8073e40ce61b35b	2026-11-10 08:39:03.395246+00	20261109010000_subscription_package_revision	\N	\N	2026-11-10 08:39:03.391454+00	1
5c3c1681-60c2-4a71-ab01-eaf867c146a2	effca12c2c98c165a4863ab32398788bef5374900f482af6d1079ba39e2d3cb6	2026-11-10 08:39:03.410743+00	20261109020000_subscription_payment_records	\N	\N	2026-11-10 08:39:03.396645+00	1
ac507e08-290d-4534-98b2-4c14e8068010	5bfc7e5b6d5e559bf2d957a01a2a18f8ebddce9e446679da61c86a7e00323e24	2026-11-10 08:39:03.41951+00	20261110000000_organization_subscription	\N	\N	2026-11-10 08:39:03.411884+00	1
1ceada97-a646-47a9-a80a-703243474064	db9bd0736742dffd8b18d8396dc994bd158a1a684c5be840ba3d13efbfba3a8f	2026-11-10 08:39:03.426939+00	20261110010000_subscription_activation	\N	\N	2026-11-10 08:39:03.42057+00	1
ec2e9df3-37da-47ac-8ed4-5ccd83a89f96	55c562c069df7e8d6a57a980e79fe8f51504d13df7d65b76cfb749e19df8a5d3	2026-11-10 08:39:03.432445+00	20261110020000_email_verification_token_type	\N	\N	2026-11-10 08:39:03.428011+00	1
31d123d6-361f-417a-ad6d-cc9b3b1f3dab	bc3b6f7c19d0b6565986b62d1549e2cb122a8b9e2994d8d77c730250ff245850	2026-11-10 09:19:36.460204+00	20261110110000_pg_trgm_search_indexes	\N	\N	2026-11-10 09:19:36.405119+00	1
\.


--
-- TOC entry 3785 (class 2606 OID 24793)
-- Name: Account Account_pkey; Type: CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."Account"
    ADD CONSTRAINT "Account_pkey" PRIMARY KEY (provider, "providerAccountId");


--
-- TOC entry 3783 (class 2606 OID 24786)
-- Name: AuditLog AuditLog_pkey; Type: CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."AuditLog"
    ADD CONSTRAINT "AuditLog_pkey" PRIMARY KEY (id);


--
-- TOC entry 3930 (class 2606 OID 25753)
-- Name: AuthToken AuthToken_pkey; Type: CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."AuthToken"
    ADD CONSTRAINT "AuthToken_pkey" PRIMARY KEY (id);


--
-- TOC entry 3721 (class 2606 OID 24706)
-- Name: Category Category_pkey; Type: CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."Category"
    ADD CONSTRAINT "Category_pkey" PRIMARY KEY (id);


--
-- TOC entry 3907 (class 2606 OID 25584)
-- Name: CustomerLoyaltyTransaction CustomerLoyaltyTransaction_pkey; Type: CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."CustomerLoyaltyTransaction"
    ADD CONSTRAINT "CustomerLoyaltyTransaction_pkey" PRIMARY KEY (id);


--
-- TOC entry 3756 (class 2606 OID 24750)
-- Name: Customer Customer_pkey; Type: CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."Customer"
    ADD CONSTRAINT "Customer_pkey" PRIMARY KEY (id);


--
-- TOC entry 3945 (class 2606 OID 25852)
-- Name: EmployeeInvitation EmployeeInvitation_pkey; Type: CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."EmployeeInvitation"
    ADD CONSTRAINT "EmployeeInvitation_pkey" PRIMARY KEY (id);


--
-- TOC entry 3919 (class 2606 OID 25633)
-- Name: GiftCardTransaction GiftCardTransaction_pkey; Type: CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."GiftCardTransaction"
    ADD CONSTRAINT "GiftCardTransaction_pkey" PRIMARY KEY (id);


--
-- TOC entry 3914 (class 2606 OID 25625)
-- Name: GiftCard GiftCard_pkey; Type: CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."GiftCard"
    ADD CONSTRAINT "GiftCard_pkey" PRIMARY KEY (id);


--
-- TOC entry 3936 (class 2606 OID 25780)
-- Name: InAppNotification InAppNotification_pkey; Type: CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."InAppNotification"
    ADD CONSTRAINT "InAppNotification_pkey" PRIMARY KEY (id);


--
-- TOC entry 3740 (class 2606 OID 24734)
-- Name: InventoryLevel InventoryLevel_pkey; Type: CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."InventoryLevel"
    ADD CONSTRAINT "InventoryLevel_pkey" PRIMARY KEY (id);


--
-- TOC entry 3744 (class 2606 OID 24742)
-- Name: InventoryMovement InventoryMovement_pkey; Type: CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."InventoryMovement"
    ADD CONSTRAINT "InventoryMovement_pkey" PRIMARY KEY (id);


--
-- TOC entry 3881 (class 2606 OID 25430)
-- Name: InventoryReservation InventoryReservation_pkey; Type: CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."InventoryReservation"
    ADD CONSTRAINT "InventoryReservation_pkey" PRIMARY KEY (id);


--
-- TOC entry 3768 (class 2606 OID 24769)
-- Name: OrderItem OrderItem_pkey; Type: CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."OrderItem"
    ADD CONSTRAINT "OrderItem_pkey" PRIMARY KEY (id);


--
-- TOC entry 3763 (class 2606 OID 24762)
-- Name: Order Order_pkey; Type: CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."Order"
    ADD CONSTRAINT "Order_pkey" PRIMARY KEY (id);


--
-- TOC entry 3710 (class 2606 OID 24689)
-- Name: OrganizationMembership OrganizationMembership_pkey; Type: CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."OrganizationMembership"
    ADD CONSTRAINT "OrganizationMembership_pkey" PRIMARY KEY (id);


--
-- TOC entry 3877 (class 2606 OID 25409)
-- Name: OrganizationStoreAssignment OrganizationStoreAssignment_pkey; Type: CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."OrganizationStoreAssignment"
    ADD CONSTRAINT "OrganizationStoreAssignment_pkey" PRIMARY KEY ("membershipId", "storeId");


--
-- TOC entry 3960 (class 2606 OID 25956)
-- Name: OrganizationSubscription OrganizationSubscription_pkey; Type: CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."OrganizationSubscription"
    ADD CONSTRAINT "OrganizationSubscription_pkey" PRIMARY KEY ("organizationId");


--
-- TOC entry 3700 (class 2606 OID 24672)
-- Name: Organization Organization_pkey; Type: CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."Organization"
    ADD CONSTRAINT "Organization_pkey" PRIMARY KEY (id);


--
-- TOC entry 3774 (class 2606 OID 24778)
-- Name: Payment Payment_pkey; Type: CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."Payment"
    ADD CONSTRAINT "Payment_pkey" PRIMARY KEY (id);


--
-- TOC entry 3948 (class 2606 OID 25873)
-- Name: PlatformAdmin PlatformAdmin_pkey; Type: CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."PlatformAdmin"
    ADD CONSTRAINT "PlatformAdmin_pkey" PRIMARY KEY ("userId");


--
-- TOC entry 3952 (class 2606 OID 25881)
-- Name: PlatformAuditEvent PlatformAuditEvent_pkey; Type: CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."PlatformAuditEvent"
    ADD CONSTRAINT "PlatformAuditEvent_pkey" PRIMARY KEY (id);


--
-- TOC entry 3890 (class 2606 OID 25478)
-- Name: PosRegisterAssignment PosRegisterAssignment_pkey; Type: CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."PosRegisterAssignment"
    ADD CONSTRAINT "PosRegisterAssignment_pkey" PRIMARY KEY ("membershipId", "registerId");


--
-- TOC entry 3885 (class 2606 OID 25456)
-- Name: PosRegister PosRegister_pkey; Type: CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."PosRegister"
    ADD CONSTRAINT "PosRegister_pkey" PRIMARY KEY (id);


--
-- TOC entry 3895 (class 2606 OID 25505)
-- Name: ProductOption ProductOption_pkey; Type: CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."ProductOption"
    ADD CONSTRAINT "ProductOption_pkey" PRIMARY KEY (id);


--
-- TOC entry 3898 (class 2606 OID 25520)
-- Name: ProductVariantOption ProductVariantOption_pkey; Type: CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."ProductVariantOption"
    ADD CONSTRAINT "ProductVariantOption_pkey" PRIMARY KEY ("variantId", "optionId");


--
-- TOC entry 3734 (class 2606 OID 24724)
-- Name: ProductVariant ProductVariant_pkey; Type: CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."ProductVariant"
    ADD CONSTRAINT "ProductVariant_pkey" PRIMARY KEY (id);


--
-- TOC entry 3727 (class 2606 OID 24714)
-- Name: Product Product_pkey; Type: CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."Product"
    ADD CONSTRAINT "Product_pkey" PRIMARY KEY (id);


--
pg_dump: creating CONSTRAINT "public.Product Product_pkey"
pg_dump: creating CONSTRAINT "public.PromotionProduct PromotionProduct_pkey"
pg_dump: creating CONSTRAINT "public.Promotion Promotion_pkey"
pg_dump: creating CONSTRAINT "public.PurchaseOrderItem PurchaseOrderItem_pkey"
pg_dump: creating CONSTRAINT "public.PurchaseOrder PurchaseOrder_pkey"
pg_dump: creating CONSTRAINT "public.Refund Refund_pkey"
pg_dump: creating CONSTRAINT "public.RegisterShift RegisterShift_pkey"
pg_dump: creating CONSTRAINT "public.SaleReturnItem SaleReturnItem_pkey"
pg_dump: creating CONSTRAINT "public.SaleReturn SaleReturn_pkey"
pg_dump: creating CONSTRAINT "public.Session Session_pkey"
pg_dump: creating CONSTRAINT "public.StockTransfer StockTransfer_pkey"
pg_dump: creating CONSTRAINT "public.Store Store_pkey"
pg_dump: creating CONSTRAINT "public.SubscriptionPackage SubscriptionPackage_pkey"
pg_dump: creating CONSTRAINT "public.SubscriptionPayment SubscriptionPayment_pkey"
pg_dump: creating CONSTRAINT "public.SupplierCreditNote SupplierCreditNote_pkey"
pg_dump: creating CONSTRAINT "public.SupplierFollowUp SupplierFollowUp_pkey"
pg_dump: creating CONSTRAINT "public.SupplierInvoicePayment SupplierInvoicePayment_pkey"
pg_dump: creating CONSTRAINT "public.SupplierInvoice SupplierInvoice_pkey"
pg_dump: creating CONSTRAINT "public.SupplierReturnItem SupplierReturnItem_pkey"
pg_dump: creating CONSTRAINT "public.SupplierReturn SupplierReturn_pkey"
pg_dump: creating CONSTRAINT "public.Supplier Supplier_pkey"
pg_dump: creating CONSTRAINT "public.TaxRateSetting TaxRateSetting_pkey"
pg_dump: creating CONSTRAINT "public.User User_pkey"
pg_dump: creating CONSTRAINT "public._prisma_migrations _prisma_migrations_pkey"
pg_dump: creating INDEX "public.AuditLog_action_trgm_idx"
pg_dump: creating INDEX "public.AuditLog_entityId_trgm_idx"
pg_dump: creating INDEX "public.AuditLog_entityType_entityId_idx"
pg_dump: creating INDEX "public.AuditLog_entityType_trgm_idx"
pg_dump: creating INDEX "public.AuditLog_organizationId_action_createdAt_id_idx"
pg_dump: creating INDEX "public.AuditLog_organizationId_createdAt_idx"
pg_dump: creating INDEX "public.AuthToken_expiresAt_idx"
pg_dump: creating INDEX "public.AuthToken_tokenHash_key"
pg_dump: creating INDEX "public.AuthToken_userId_type_createdAt_idx"
pg_dump: creating INDEX "public.Category_name_trgm_idx"
pg_dump: creating INDEX "public.Category_organizationId_idx"
pg_dump: creating INDEX "public.Category_organizationId_name_key"
pg_dump: creating INDEX "public.CustomerLoyaltyTransaction_orderId_type_idx"
pg_dump: creating INDEX "public.CustomerLoyaltyTransaction_organizationId_customerId_createdAt_"
pg_dump: creating INDEX "public.CustomerLoyaltyTransaction_refundId_type_key"
pg_dump: creating INDEX "public.Customer_email_trgm_idx"
pg_dump: creating INDEX "public.Customer_firstName_trgm_idx"
pg_dump: creating INDEX "public.Customer_lastName_trgm_idx"
pg_dump: creating INDEX "public.Customer_organizationId_archivedAt_idx"
-- TOC entry 3923 (class 2606 OID 25682)
-- Name: PromotionProduct PromotionProduct_pkey; Type: CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."PromotionProduct"
    ADD CONSTRAINT "PromotionProduct_pkey" PRIMARY KEY ("promotionId", "productId");


--
-- TOC entry 3903 (class 2606 OID 25546)
-- Name: Promotion Promotion_pkey; Type: CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."Promotion"
    ADD CONSTRAINT "Promotion_pkey" PRIMARY KEY (id);


--
-- TOC entry 3814 (class 2606 OID 25023)
-- Name: PurchaseOrderItem PurchaseOrderItem_pkey; Type: CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."PurchaseOrderItem"
    ADD CONSTRAINT "PurchaseOrderItem_pkey" PRIMARY KEY (id);


--
-- TOC entry 3810 (class 2606 OID 25015)
-- Name: PurchaseOrder PurchaseOrder_pkey; Type: CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."PurchaseOrder"
    ADD CONSTRAINT "PurchaseOrder_pkey" PRIMARY KEY (id);


--
-- TOC entry 3843 (class 2606 OID 25204)
-- Name: Refund Refund_pkey; Type: CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."Refund"
    ADD CONSTRAINT "Refund_pkey" PRIMARY KEY (id);


--
-- TOC entry 3835 (class 2606 OID 25159)
-- Name: RegisterShift RegisterShift_pkey; Type: CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."RegisterShift"
    ADD CONSTRAINT "RegisterShift_pkey" PRIMARY KEY (id);


--
-- TOC entry 3853 (class 2606 OID 25222)
-- Name: SaleReturnItem SaleReturnItem_pkey; Type: CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."SaleReturnItem"
    ADD CONSTRAINT "SaleReturnItem_pkey" PRIMARY KEY (id);


--
-- TOC entry 3848 (class 2606 OID 25212)
-- Name: SaleReturn SaleReturn_pkey; Type: CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."SaleReturn"
    ADD CONSTRAINT "SaleReturn_pkey" PRIMARY KEY (id);


--
-- TOC entry 3787 (class 2606 OID 24800)
-- Name: Session Session_pkey; Type: CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."Session"
    ADD CONSTRAINT "Session_pkey" PRIMARY KEY ("sessionToken");


--
-- TOC entry 3821 (class 2606 OID 25065)
-- Name: StockTransfer StockTransfer_pkey; Type: CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."StockTransfer"
    ADD CONSTRAINT "StockTransfer_pkey" PRIMARY KEY (id);


--
-- TOC entry 3716 (class 2606 OID 24698)
-- Name: Store Store_pkey; Type: CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."Store"
    ADD CONSTRAINT "Store_pkey" PRIMARY KEY (id);


--
-- TOC entry 3954 (class 2606 OID 25904)
-- Name: SubscriptionPackage SubscriptionPackage_pkey; Type: CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."SubscriptionPackage"
    ADD CONSTRAINT "SubscriptionPackage_pkey" PRIMARY KEY (id);


--
-- TOC entry 3958 (class 2606 OID 25921)
-- Name: SubscriptionPayment SubscriptionPayment_pkey; Type: CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."SubscriptionPayment"
    ADD CONSTRAINT "SubscriptionPayment_pkey" PRIMARY KEY (id);


--
-- TOC entry 3873 (class 2606 OID 25322)
-- Name: SupplierCreditNote SupplierCreditNote_pkey; Type: CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."SupplierCreditNote"
    ADD CONSTRAINT "SupplierCreditNote_pkey" PRIMARY KEY (id);


--
-- TOC entry 3927 (class 2606 OID 25716)
-- Name: SupplierFollowUp SupplierFollowUp_pkey; Type: CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."SupplierFollowUp"
    ADD CONSTRAINT "SupplierFollowUp_pkey" PRIMARY KEY (id);


--
-- TOC entry 3867 (class 2606 OID 25312)
-- Name: SupplierInvoicePayment SupplierInvoicePayment_pkey; Type: CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."SupplierInvoicePayment"
    ADD CONSTRAINT "SupplierInvoicePayment_pkey" PRIMARY KEY (id);


--
-- TOC entry 3861 (class 2606 OID 25302)
-- Name: SupplierInvoice SupplierInvoice_pkey; Type: CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."SupplierInvoice"
    ADD CONSTRAINT "SupplierInvoice_pkey" PRIMARY KEY (id);


--
-- TOC entry 3829 (class 2606 OID 25111)
-- Name: SupplierReturnItem SupplierReturnItem_pkey; Type: CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."SupplierReturnItem"
    ADD CONSTRAINT "SupplierReturnItem_pkey" PRIMARY KEY (id);


--
-- TOC entry 3825 (class 2606 OID 25102)
-- Name: SupplierReturn SupplierReturn_pkey; Type: CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."SupplierReturn"
    ADD CONSTRAINT "SupplierReturn_pkey" PRIMARY KEY (id);


--
-- TOC entry 3802 (class 2606 OID 24987)
-- Name: Supplier Supplier_pkey; Type: CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."Supplier"
    ADD CONSTRAINT "Supplier_pkey" PRIMARY KEY (id);


--
-- TOC entry 3941 (class 2606 OID 25837)
-- Name: TaxRateSetting TaxRateSetting_pkey; Type: CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."TaxRateSetting"
    ADD CONSTRAINT "TaxRateSetting_pkey" PRIMARY KEY (id);


--
-- TOC entry 3706 (class 2606 OID 24680)
-- Name: User User_pkey; Type: CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."User"
    ADD CONSTRAINT "User_pkey" PRIMARY KEY (id);


--
-- TOC entry 3698 (class 2606 OID 24585)
-- Name: _prisma_migrations _prisma_migrations_pkey; Type: CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public._prisma_migrations
    ADD CONSTRAINT _prisma_migrations_pkey PRIMARY KEY (id);


--
-- TOC entry 3776 (class 1259 OID 26080)
-- Name: AuditLog_action_trgm_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "AuditLog_action_trgm_idx" ON public."AuditLog" USING gin (action public.gin_trgm_ops);


--
-- TOC entry 3777 (class 1259 OID 26082)
pg_dump: creating INDEX "public.Customer_organizationId_email_idx"
pg_dump: creating INDEX "public.Customer_organizationId_id_key"
pg_dump: creating INDEX "public.Customer_organizationId_phone_idx"
pg_dump: creating INDEX "public.Customer_phone_trgm_idx"
pg_dump: creating INDEX "public.EmployeeInvitation_expiresAt_idx"
pg_dump: creating INDEX "public.EmployeeInvitation_organizationId_email_expiresAt_idx"
pg_dump: creating INDEX "public.EmployeeInvitation_tokenHash_key"
pg_dump: creating INDEX "public.GiftCardTransaction_orderId_giftCardId_type_key"
pg_dump: creating INDEX "public.GiftCardTransaction_organizationId_createdAt_id_idx"
-- Name: AuditLog_entityId_trgm_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "AuditLog_entityId_trgm_idx" ON public."AuditLog" USING gin ("entityId" public.gin_trgm_ops);


--
-- TOC entry 3778 (class 1259 OID 24833)
-- Name: AuditLog_entityType_entityId_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "AuditLog_entityType_entityId_idx" ON public."AuditLog" USING btree ("entityType", "entityId");


--
-- TOC entry 3779 (class 1259 OID 26081)
-- Name: AuditLog_entityType_trgm_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "AuditLog_entityType_trgm_idx" ON public."AuditLog" USING gin ("entityType" public.gin_trgm_ops);


--
-- TOC entry 3780 (class 1259 OID 25740)
-- Name: AuditLog_organizationId_action_createdAt_id_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "AuditLog_organizationId_action_createdAt_id_idx" ON public."AuditLog" USING btree ("organizationId", action, "createdAt", id);


--
-- TOC entry 3781 (class 1259 OID 24832)
-- Name: AuditLog_organizationId_createdAt_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "AuditLog_organizationId_createdAt_idx" ON public."AuditLog" USING btree ("organizationId", "createdAt");


--
-- TOC entry 3928 (class 1259 OID 25756)
-- Name: AuthToken_expiresAt_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "AuthToken_expiresAt_idx" ON public."AuthToken" USING btree ("expiresAt");


--
-- TOC entry 3931 (class 1259 OID 25754)
-- Name: AuthToken_tokenHash_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "AuthToken_tokenHash_key" ON public."AuthToken" USING btree ("tokenHash");


--
-- TOC entry 3932 (class 1259 OID 25755)
-- Name: AuthToken_userId_type_createdAt_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "AuthToken_userId_type_createdAt_idx" ON public."AuthToken" USING btree ("userId", type, "createdAt");


--
-- TOC entry 3717 (class 1259 OID 26059)
-- Name: Category_name_trgm_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "Category_name_trgm_idx" ON public."Category" USING gin (name public.gin_trgm_ops);


--
-- TOC entry 3718 (class 1259 OID 24812)
-- Name: Category_organizationId_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "Category_organizationId_idx" ON public."Category" USING btree ("organizationId");


--
-- TOC entry 3719 (class 1259 OID 24813)
-- Name: Category_organizationId_name_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "Category_organizationId_name_key" ON public."Category" USING btree ("organizationId", name);


--
-- TOC entry 3904 (class 1259 OID 25585)
-- Name: CustomerLoyaltyTransaction_orderId_type_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "CustomerLoyaltyTransaction_orderId_type_idx" ON public."CustomerLoyaltyTransaction" USING btree ("orderId", type);


--
-- TOC entry 3905 (class 1259 OID 25587)
-- Name: CustomerLoyaltyTransaction_organizationId_customerId_createdAt_; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "CustomerLoyaltyTransaction_organizationId_customerId_createdAt_" ON public."CustomerLoyaltyTransaction" USING btree ("organizationId", "customerId", "createdAt");


--
-- TOC entry 3908 (class 1259 OID 25586)
-- Name: CustomerLoyaltyTransaction_refundId_type_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "CustomerLoyaltyTransaction_refundId_type_key" ON public."CustomerLoyaltyTransaction" USING btree ("refundId", type);


--
-- TOC entry 3747 (class 1259 OID 26065)
-- Name: Customer_email_trgm_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "Customer_email_trgm_idx" ON public."Customer" USING gin (email public.gin_trgm_ops);


--
-- TOC entry 3748 (class 1259 OID 26063)
-- Name: Customer_firstName_trgm_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "Customer_firstName_trgm_idx" ON public."Customer" USING gin ("firstName" public.gin_trgm_ops);


--
-- TOC entry 3749 (class 1259 OID 26064)
-- Name: Customer_lastName_trgm_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "Customer_lastName_trgm_idx" ON public."Customer" USING gin ("lastName" public.gin_trgm_ops);


--
-- TOC entry 3750 (class 1259 OID 24979)
-- Name: Customer_organizationId_archivedAt_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "Customer_organizationId_archivedAt_idx" ON public."Customer" USING btree ("organizationId", "archivedAt");


--
-- TOC entry 3751 (class 1259 OID 24823)
-- Name: Customer_organizationId_email_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "Customer_organizationId_email_idx" ON public."Customer" USING btree ("organizationId", email);


--
-- TOC entry 3752 (class 1259 OID 25574)
-- Name: Customer_organizationId_id_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "Customer_organizationId_id_key" ON public."Customer" USING btree ("organizationId", id);


--
-- TOC entry 3753 (class 1259 OID 24824)
-- Name: Customer_organizationId_phone_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "Customer_organizationId_phone_idx" ON public."Customer" USING btree ("organizationId", phone);


--
-- TOC entry 3754 (class 1259 OID 26066)
-- Name: Customer_phone_trgm_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "Customer_phone_trgm_idx" ON public."Customer" USING gin (phone public.gin_trgm_ops);


--
-- TOC entry 3942 (class 1259 OID 25855)
-- Name: EmployeeInvitation_expiresAt_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "EmployeeInvitation_expiresAt_idx" ON public."EmployeeInvitation" USING btree ("expiresAt");


--
-- TOC entry 3943 (class 1259 OID 25854)
-- Name: EmployeeInvitation_organizationId_email_expiresAt_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "EmployeeInvitation_organizationId_email_expiresAt_idx" ON public."EmployeeInvitation" USING btree ("organizationId", email, "expiresAt");


--
-- TOC entry 3946 (class 1259 OID 25853)
-- Name: EmployeeInvitation_tokenHash_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "EmployeeInvitation_tokenHash_key" ON public."EmployeeInvitation" USING btree ("tokenHash");


--
-- TOC entry 3915 (class 1259 OID 25637)
-- Name: GiftCardTransaction_orderId_giftCardId_type_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "GiftCardTransaction_orderId_giftCardId_type_key" ON public."GiftCardTransaction" USING btree ("orderId", "giftCardId", type);


--
-- TOC entry 3916 (class 1259 OID 25741)
-- Name: GiftCardTransaction_organizationId_createdAt_id_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "GiftCardTransaction_organizationId_createdAt_id_idx" ON public."GiftCardTransaction" USING btree ("organizationId", "createdAt", id);


--
-- TOC entry 3917 (class 1259 OID 25639)
-- Name: GiftCardTransaction_organizationId_giftCardId_createdAt_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "GiftCardTransaction_organizationId_giftCardId_createdAt_idx" ON public."GiftCardTransaction" USING btree ("organizationId", "giftCardId", "createdAt");


--
-- TOC entry 3920 (class 1259 OID 25638)
-- Name: GiftCardTransaction_refundId_giftCardId_type_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "GiftCardTransaction_refundId_giftCardId_type_key" ON public."GiftCardTransaction" USING btree ("refundId", "giftCardId", type);


--
-- TOC entry 3909 (class 1259 OID 26079)
-- Name: GiftCard_codeLastFour_trgm_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "GiftCard_codeLastFour_trgm_idx" ON public."GiftCard" USING gin ("codeLastFour" public.gin_trgm_ops);


--
-- TOC entry 3910 (class 1259 OID 25636)
-- Name: GiftCard_organizationId_active_createdAt_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "GiftCard_organizationId_active_createdAt_idx" ON public."GiftCard" USING btree ("organizationId", active, "createdAt");


--
-- TOC entry 3911 (class 1259 OID 25634)
-- Name: GiftCard_organizationId_codeHash_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "GiftCard_organizationId_codeHash_key" ON public."GiftCard" USING btree ("organizationId", "codeHash");


--
-- TOC entry 3912 (class 1259 OID 25635)
-- Name: GiftCard_organizationId_id_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "GiftCard_organizationId_id_key" ON public."GiftCard" USING btree ("organizationId", id);


--
-- TOC entry 3933 (class 1259 OID 25783)
-- Name: InAppNotification_emailSentAt_emailAttemptAt_idx; Type: INDEX; Schema: public; Owner: saleserp_app
pg_dump: creating INDEX "public.GiftCardTransaction_organizationId_giftCardId_createdAt_idx"
pg_dump: creating INDEX "public.GiftCardTransaction_refundId_giftCardId_type_key"
pg_dump: creating INDEX "public.GiftCard_codeLastFour_trgm_idx"
pg_dump: creating INDEX "public.GiftCard_organizationId_active_createdAt_idx"
pg_dump: creating INDEX "public.GiftCard_organizationId_codeHash_key"
pg_dump: creating INDEX "public.GiftCard_organizationId_id_key"
pg_dump: creating INDEX "public.InAppNotification_emailSentAt_emailAttemptAt_idx"
pg_dump: creating INDEX "public.InAppNotification_membershipId_eventKey_key"
pg_dump: creating INDEX "public.InventoryLevel_organizationId_quantity_idx"
pg_dump: creating INDEX "public.InventoryLevel_storeId_variantId_key"
--

CREATE INDEX "InAppNotification_emailSentAt_emailAttemptAt_idx" ON public."InAppNotification" USING btree ("emailSentAt", "emailAttemptAt");


--
-- TOC entry 3934 (class 1259 OID 25781)
-- Name: InAppNotification_membershipId_eventKey_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "InAppNotification_membershipId_eventKey_key" ON public."InAppNotification" USING btree ("membershipId", "eventKey");


--
-- TOC entry 3738 (class 1259 OID 24819)
-- Name: InventoryLevel_organizationId_quantity_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "InventoryLevel_organizationId_quantity_idx" ON public."InventoryLevel" USING btree ("organizationId", quantity);


--
-- TOC entry 3741 (class 1259 OID 24820)
-- Name: InventoryLevel_storeId_variantId_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "InventoryLevel_storeId_variantId_key" ON public."InventoryLevel" USING btree ("storeId", "variantId");


--
-- TOC entry 3742 (class 1259 OID 24821)
-- Name: InventoryMovement_organizationId_createdAt_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "InventoryMovement_organizationId_createdAt_idx" ON public."InventoryMovement" USING btree ("organizationId", "createdAt");


--
-- TOC entry 3745 (class 1259 OID 26072)
-- Name: InventoryMovement_reason_trgm_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "InventoryMovement_reason_trgm_idx" ON public."InventoryMovement" USING gin (reason public.gin_trgm_ops);


--
-- TOC entry 3746 (class 1259 OID 24822)
-- Name: InventoryMovement_storeId_variantId_createdAt_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "InventoryMovement_storeId_variantId_createdAt_idx" ON public."InventoryMovement" USING btree ("storeId", "variantId", "createdAt");


--
-- TOC entry 3878 (class 1259 OID 25431)
-- Name: InventoryReservation_orderId_variantId_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "InventoryReservation_orderId_variantId_key" ON public."InventoryReservation" USING btree ("orderId", "variantId");


--
-- TOC entry 3879 (class 1259 OID 25432)
-- Name: InventoryReservation_organizationId_storeId_variantId_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "InventoryReservation_organizationId_storeId_variantId_idx" ON public."InventoryReservation" USING btree ("organizationId", "storeId", "variantId");


--
-- TOC entry 3766 (class 1259 OID 24828)
-- Name: OrderItem_orderId_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "OrderItem_orderId_idx" ON public."OrderItem" USING btree ("orderId");


--
-- TOC entry 3769 (class 1259 OID 26077)
-- Name: OrderItem_productName_trgm_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "OrderItem_productName_trgm_idx" ON public."OrderItem" USING gin ("productName" public.gin_trgm_ops);


--
-- TOC entry 3770 (class 1259 OID 26078)
-- Name: OrderItem_sku_trgm_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "OrderItem_sku_trgm_idx" ON public."OrderItem" USING gin (sku public.gin_trgm_ops);


--
-- TOC entry 3757 (class 1259 OID 25575)
-- Name: Order_organizationId_id_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "Order_organizationId_id_key" ON public."Order" USING btree ("organizationId", id);


--
-- TOC entry 3758 (class 1259 OID 24827)
-- Name: Order_organizationId_number_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "Order_organizationId_number_key" ON public."Order" USING btree ("organizationId", number);
pg_dump: creating INDEX "public.InventoryMovement_organizationId_createdAt_idx"
pg_dump: creating INDEX "public.InventoryMovement_reason_trgm_idx"
pg_dump: creating INDEX "public.InventoryMovement_storeId_variantId_createdAt_idx"
pg_dump: creating INDEX "public.InventoryReservation_orderId_variantId_key"
pg_dump: creating INDEX "public.InventoryReservation_organizationId_storeId_variantId_idx"
pg_dump: creating INDEX "public.OrderItem_orderId_idx"
pg_dump: creating INDEX "public.OrderItem_productName_trgm_idx"
pg_dump: creating INDEX "public.OrderItem_sku_trgm_idx"
pg_dump: creating INDEX "public.Order_organizationId_id_key"
pg_dump: creating INDEX "public.Order_organizationId_number_key"
pg_dump: creating INDEX "public.Order_organizationId_promotionId_idx"
pg_dump: creating INDEX "public.Order_organizationId_status_createdAt_idx"
pg_dump: creating INDEX "public.Order_organizationId_storeId_id_key"
pg_dump: creating INDEX "public.Order_registerShiftId_idx"
pg_dump: creating INDEX "public.Order_storeId_createdAt_idx"
pg_dump: creating INDEX "public.OrganizationMembership_organizationId_id_key"
pg_dump: creating INDEX "public.OrganizationMembership_organizationId_userId_key"
pg_dump: creating INDEX "public.OrganizationMembership_userId_idx"
pg_dump: creating INDEX "public.OrganizationStoreAssignment_organizationId_storeId_idx"
pg_dump: creating INDEX "public.Organization_slug_key"
pg_dump: creating INDEX "public.Payment_idempotencyKey_key"
pg_dump: creating INDEX "public.Payment_orderId_status_idx"
pg_dump: creating INDEX "public.Payment_provider_providerRef_idx"
pg_dump: creating INDEX "public.PlatformAuditEvent_actorId_createdAt_idx"
pg_dump: creating INDEX "public.PlatformAuditEvent_organizationId_createdAt_idx"
pg_dump: creating INDEX "public.PosRegisterAssignment_organizationId_storeId_registerId_idx"
pg_dump: creating INDEX "public.PosRegister_organizationId_storeId_active_idx"
pg_dump: creating INDEX "public.PosRegister_organizationId_storeId_id_key"
pg_dump: creating INDEX "public.PosRegister_storeId_code_key"


--
-- TOC entry 3759 (class 1259 OID 25555)
-- Name: Order_organizationId_promotionId_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "Order_organizationId_promotionId_idx" ON public."Order" USING btree ("organizationId", "promotionId");


--
-- TOC entry 3760 (class 1259 OID 24825)
-- Name: Order_organizationId_status_createdAt_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "Order_organizationId_status_createdAt_idx" ON public."Order" USING btree ("organizationId", status, "createdAt");


--
-- TOC entry 3761 (class 1259 OID 25422)
-- Name: Order_organizationId_storeId_id_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "Order_organizationId_storeId_id_key" ON public."Order" USING btree ("organizationId", "storeId", id);


--
-- TOC entry 3764 (class 1259 OID 25187)
-- Name: Order_registerShiftId_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "Order_registerShiftId_idx" ON public."Order" USING btree ("registerShiftId");


--
-- TOC entry 3765 (class 1259 OID 24826)
-- Name: Order_storeId_createdAt_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "Order_storeId_createdAt_idx" ON public."Order" USING btree ("storeId", "createdAt");


--
-- TOC entry 3707 (class 1259 OID 25410)
-- Name: OrganizationMembership_organizationId_id_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "OrganizationMembership_organizationId_id_key" ON public."OrganizationMembership" USING btree ("organizationId", id);


--
-- TOC entry 3708 (class 1259 OID 24809)
-- Name: OrganizationMembership_organizationId_userId_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "OrganizationMembership_organizationId_userId_key" ON public."OrganizationMembership" USING btree ("organizationId", "userId");


--
-- TOC entry 3711 (class 1259 OID 24808)
-- Name: OrganizationMembership_userId_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "OrganizationMembership_userId_idx" ON public."OrganizationMembership" USING btree ("userId");


--
-- TOC entry 3875 (class 1259 OID 25411)
-- Name: OrganizationStoreAssignment_organizationId_storeId_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "OrganizationStoreAssignment_organizationId_storeId_idx" ON public."OrganizationStoreAssignment" USING btree ("organizationId", "storeId");


--
-- TOC entry 3701 (class 1259 OID 24806)
-- Name: Organization_slug_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "Organization_slug_key" ON public."Organization" USING btree (slug);


--
-- TOC entry 3771 (class 1259 OID 24829)
-- Name: Payment_idempotencyKey_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "Payment_idempotencyKey_key" ON public."Payment" USING btree ("idempotencyKey");


--
-- TOC entry 3772 (class 1259 OID 24830)
-- Name: Payment_orderId_status_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "Payment_orderId_status_idx" ON public."Payment" USING btree ("orderId", status);


--
-- TOC entry 3775 (class 1259 OID 24831)
-- Name: Payment_provider_providerRef_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "Payment_provider_providerRef_idx" ON public."Payment" USING btree (provider, "providerRef");


--
-- TOC entry 3949 (class 1259 OID 25882)
-- Name: PlatformAuditEvent_actorId_createdAt_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "PlatformAuditEvent_actorId_createdAt_idx" ON public."PlatformAuditEvent" USING btree ("actorId", "createdAt");


--
-- TOC entry 3950 (class 1259 OID 25883)
-- Name: PlatformAuditEvent_organizationId_createdAt_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "PlatformAuditEvent_organizationId_createdAt_idx" ON public."PlatformAuditEvent" USING btree ("organizationId", "createdAt");


--
-- TOC entry 3888 (class 1259 OID 25479)
-- Name: PosRegisterAssignment_organizationId_storeId_registerId_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "PosRegisterAssignment_organizationId_storeId_registerId_idx" ON public."PosRegisterAssignment" USING btree ("organizationId", "storeId", "registerId");


--
-- TOC entry 3882 (class 1259 OID 25460)
-- Name: PosRegister_organizationId_storeId_active_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "PosRegister_organizationId_storeId_active_idx" ON public."PosRegister" USING btree ("organizationId", "storeId", active);


--
-- TOC entry 3883 (class 1259 OID 25457)
-- Name: PosRegister_organizationId_storeId_id_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "PosRegister_organizationId_storeId_id_key" ON public."PosRegister" USING btree ("organizationId", "storeId", id);


--
-- TOC entry 3886 (class 1259 OID 25459)
-- Name: PosRegister_storeId_code_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "PosRegister_storeId_code_key" ON public."PosRegister" USING btree ("storeId", code);


--
-- TOC entry 3887 (class 1259 OID 25458)
-- Name: PosRegister_storeId_name_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "PosRegister_storeId_name_key" ON public."PosRegister" USING btree ("storeId", name);


--
-- TOC entry 3891 (class 1259 OID 25508)
-- Name: ProductOption_organizationId_createdAt_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "ProductOption_organizationId_createdAt_idx" ON public."ProductOption" USING btree ("organizationId", "createdAt");


--
-- TOC entry 3892 (class 1259 OID 25507)
-- Name: ProductOption_organizationId_id_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "ProductOption_organizationId_id_key" ON public."ProductOption" USING btree ("organizationId", id);


--
-- TOC entry 3893 (class 1259 OID 25506)
-- Name: ProductOption_organizationId_name_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "ProductOption_organizationId_name_key" ON public."ProductOption" USING btree ("organizationId", name);


--
-- TOC entry 3896 (class 1259 OID 25521)
-- Name: ProductVariantOption_organizationId_optionId_value_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "ProductVariantOption_organizationId_optionId_value_idx" ON public."ProductVariantOption" USING btree ("organizationId", "optionId", value);


--
pg_dump: creating INDEX "public.PosRegister_storeId_name_key"
pg_dump: creating INDEX "public.ProductOption_organizationId_createdAt_idx"
pg_dump: creating INDEX "public.ProductOption_organizationId_id_key"
pg_dump: creating INDEX "public.ProductOption_organizationId_name_key"
pg_dump: creating INDEX "public.ProductVariantOption_organizationId_optionId_value_idx"
pg_dump: creating INDEX "public.ProductVariant_barcode_idx"
pg_dump: creating INDEX "public.ProductVariant_barcode_trgm_idx"
pg_dump: creating INDEX "public.ProductVariant_name_trgm_idx"
pg_dump: creating INDEX "public.ProductVariant_organizationId_id_key"
pg_dump: creating INDEX "public.ProductVariant_organizationId_sku_key"
pg_dump: creating INDEX "public.ProductVariant_productId_sku_key"
pg_dump: creating INDEX "public.ProductVariant_sku_idx"
pg_dump: creating INDEX "public.ProductVariant_sku_trgm_idx"
pg_dump: creating INDEX "public.Product_categoryId_idx"
pg_dump: creating INDEX "public.Product_name_trgm_idx"
pg_dump: creating INDEX "public.Product_organizationId_archivedAt_idx"
pg_dump: creating INDEX "public.Product_organizationId_id_key"
pg_dump: creating INDEX "public.PromotionProduct_organizationId_productId_idx"
pg_dump: creating INDEX "public.Promotion_organizationId_active_createdAt_idx"
pg_dump: creating INDEX "public.Promotion_organizationId_code_key"
pg_dump: creating INDEX "public.Promotion_organizationId_id_key"
pg_dump: creating INDEX "public.PurchaseOrderItem_productName_trgm_idx"
pg_dump: creating INDEX "public.PurchaseOrderItem_purchaseOrderId_idx"
pg_dump: creating INDEX "public.PurchaseOrderItem_sku_trgm_idx"
pg_dump: creating INDEX "public.PurchaseOrder_notes_trgm_idx"
pg_dump: creating INDEX "public.PurchaseOrder_organizationId_id_key"
pg_dump: creating INDEX "public.PurchaseOrder_organizationId_number_key"
pg_dump: creating INDEX "public.PurchaseOrder_organizationId_status_createdAt_idx"
pg_dump: creating INDEX "public.PurchaseOrder_organizationId_storeId_id_key"
pg_dump: creating INDEX "public.PurchaseOrder_organizationId_storeId_status_nextFollowUpAt_idx"
pg_dump: creating INDEX "public.PurchaseOrder_storeId_createdAt_idx"
pg_dump: creating INDEX "public.PurchaseOrder_supplierId_createdAt_idx"
pg_dump: creating INDEX "public.Refund_idempotencyKey_key"
pg_dump: creating INDEX "public.Refund_orderId_createdAt_idx"
pg_dump: creating INDEX "public.Refund_organizationId_createdAt_idx"
pg_dump: creating INDEX "public.Refund_organizationId_id_key"
-- TOC entry 3728 (class 1259 OID 24817)
-- Name: ProductVariant_barcode_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "ProductVariant_barcode_idx" ON public."ProductVariant" USING btree (barcode);


--
-- TOC entry 3729 (class 1259 OID 26062)
-- Name: ProductVariant_barcode_trgm_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "ProductVariant_barcode_trgm_idx" ON public."ProductVariant" USING gin (barcode public.gin_trgm_ops);


--
-- TOC entry 3730 (class 1259 OID 26060)
-- Name: ProductVariant_name_trgm_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "ProductVariant_name_trgm_idx" ON public."ProductVariant" USING gin (name public.gin_trgm_ops);


--
-- TOC entry 3731 (class 1259 OID 25497)
-- Name: ProductVariant_organizationId_id_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "ProductVariant_organizationId_id_key" ON public."ProductVariant" USING btree ("organizationId", id);


--
-- TOC entry 3732 (class 1259 OID 24967)
-- Name: ProductVariant_organizationId_sku_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "ProductVariant_organizationId_sku_key" ON public."ProductVariant" USING btree ("organizationId", sku);


--
-- TOC entry 3735 (class 1259 OID 24818)
-- Name: ProductVariant_productId_sku_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "ProductVariant_productId_sku_key" ON public."ProductVariant" USING btree ("productId", sku);


--
-- TOC entry 3736 (class 1259 OID 24816)
-- Name: ProductVariant_sku_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "ProductVariant_sku_idx" ON public."ProductVariant" USING btree (sku);


--
-- TOC entry 3737 (class 1259 OID 26061)
-- Name: ProductVariant_sku_trgm_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "ProductVariant_sku_trgm_idx" ON public."ProductVariant" USING gin (sku public.gin_trgm_ops);


--
-- TOC entry 3722 (class 1259 OID 24815)
-- Name: Product_categoryId_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "Product_categoryId_idx" ON public."Product" USING btree ("categoryId");


--
-- TOC entry 3723 (class 1259 OID 26058)
-- Name: Product_name_trgm_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "Product_name_trgm_idx" ON public."Product" USING gin (name public.gin_trgm_ops);


--
-- TOC entry 3724 (class 1259 OID 24814)
-- Name: Product_organizationId_archivedAt_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "Product_organizationId_archivedAt_idx" ON public."Product" USING btree ("organizationId", "archivedAt");


--
-- TOC entry 3725 (class 1259 OID 24973)
-- Name: Product_organizationId_id_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "Product_organizationId_id_key" ON public."Product" USING btree ("organizationId", id);


--
-- TOC entry 3921 (class 1259 OID 25683)
-- Name: PromotionProduct_organizationId_productId_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "PromotionProduct_organizationId_productId_idx" ON public."PromotionProduct" USING btree ("organizationId", "productId");


--
-- TOC entry 3899 (class 1259 OID 25549)
-- Name: Promotion_organizationId_active_createdAt_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "Promotion_organizationId_active_createdAt_idx" ON public."Promotion" USING btree ("organizationId", active, "createdAt");


--
-- TOC entry 3900 (class 1259 OID 25547)
-- Name: Promotion_organizationId_code_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "Promotion_organizationId_code_key" ON public."Promotion" USING btree ("organizationId", code);


--
-- TOC entry 3901 (class 1259 OID 25548)
-- Name: Promotion_organizationId_id_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "Promotion_organizationId_id_key" ON public."Promotion" USING btree ("organizationId", id);


--
-- TOC entry 3815 (class 1259 OID 26074)
-- Name: PurchaseOrderItem_productName_trgm_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "PurchaseOrderItem_productName_trgm_idx" ON public."PurchaseOrderItem" USING gin ("productName" public.gin_trgm_ops);


--
-- TOC entry 3816 (class 1259 OID 25030)
-- Name: PurchaseOrderItem_purchaseOrderId_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "PurchaseOrderItem_purchaseOrderId_idx" ON public."PurchaseOrderItem" USING btree ("purchaseOrderId");


--
-- TOC entry 3817 (class 1259 OID 26075)
-- Name: PurchaseOrderItem_sku_trgm_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "PurchaseOrderItem_sku_trgm_idx" ON public."PurchaseOrderItem" USING gin (sku public.gin_trgm_ops);


--
-- TOC entry 3803 (class 1259 OID 26073)
-- Name: PurchaseOrder_notes_trgm_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "PurchaseOrder_notes_trgm_idx" ON public."PurchaseOrder" USING gin (notes public.gin_trgm_ops);


--
-- TOC entry 3804 (class 1259 OID 25115)
-- Name: PurchaseOrder_organizationId_id_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "PurchaseOrder_organizationId_id_key" ON public."PurchaseOrder" USING btree ("organizationId", id);


--
-- TOC entry 3805 (class 1259 OID 25024)
-- Name: PurchaseOrder_organizationId_number_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "PurchaseOrder_organizationId_number_key" ON public."PurchaseOrder" USING btree ("organizationId", number);


--
-- TOC entry 3806 (class 1259 OID 25027)
-- Name: PurchaseOrder_organizationId_status_createdAt_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "PurchaseOrder_organizationId_status_createdAt_idx" ON public."PurchaseOrder" USING btree ("organizationId", status, "createdAt");


--
-- TOC entry 3807 (class 1259 OID 25326)
-- Name: PurchaseOrder_organizationId_storeId_id_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "PurchaseOrder_organizationId_storeId_id_key" ON public."PurchaseOrder" USING btree ("organizationId", "storeId", id);


--
-- TOC entry 3808 (class 1259 OID 25739)
-- Name: PurchaseOrder_organizationId_storeId_status_nextFollowUpAt_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "PurchaseOrder_organizationId_storeId_status_nextFollowUpAt_idx" ON public."PurchaseOrder" USING btree ("organizationId", "storeId", status, "nextFollowUpAt");


--
-- TOC entry 3811 (class 1259 OID 25028)
-- Name: PurchaseOrder_storeId_createdAt_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "PurchaseOrder_storeId_createdAt_idx" ON public."PurchaseOrder" USING btree ("storeId", "createdAt");


--
-- TOC entry 3812 (class 1259 OID 25029)
-- Name: PurchaseOrder_supplierId_createdAt_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "PurchaseOrder_supplierId_createdAt_idx" ON public."PurchaseOrder" USING btree ("supplierId", "createdAt");


--
-- TOC entry 3838 (class 1259 OID 25223)
-- Name: Refund_idempotencyKey_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "Refund_idempotencyKey_key" ON public."Refund" USING btree ("idempotencyKey");


--
-- TOC entry 3839 (class 1259 OID 25228)
-- Name: Refund_orderId_createdAt_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "Refund_orderId_createdAt_idx" ON public."Refund" USING btree ("orderId", "createdAt");


--
-- TOC entry 3840 (class 1259 OID 25226)
-- Name: Refund_organizationId_createdAt_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "Refund_organizationId_createdAt_idx" ON public."Refund" USING btree ("organizationId", "createdAt");


--
-- TOC entry 3841 (class 1259 OID 25576)
-- Name: Refund_organizationId_id_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "Refund_organizationId_id_key" ON public."Refund" USING btree ("organizationId", id);


--
-- TOC entry 3844 (class 1259 OID 25227)
-- Name: Refund_storeId_createdAt_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "Refund_storeId_createdAt_idx" ON public."Refund" USING btree ("storeId", "createdAt");


--
-- TOC entry 3832 (class 1259 OID 25496)
-- Name: RegisterShift_one_open_per_register_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "RegisterShift_one_open_per_register_key" ON public."RegisterShift" USING btree ("registerId") WHERE ("closedAt" IS NULL);


--
-- TOC entry 3833 (class 1259 OID 25161)
-- Name: RegisterShift_organizationId_openedAt_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "RegisterShift_organizationId_openedAt_idx" ON public."RegisterShift" USING btree ("organizationId", "openedAt");


--
-- TOC entry 3836 (class 1259 OID 25495)
-- Name: RegisterShift_registerId_openedAt_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "RegisterShift_registerId_openedAt_idx" ON public."RegisterShift" USING btree ("registerId", "openedAt");


--
-- TOC entry 3837 (class 1259 OID 25162)
-- Name: RegisterShift_storeId_openedAt_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "RegisterShift_storeId_openedAt_idx" ON public."RegisterShift" USING btree ("storeId", "openedAt");


--
-- TOC entry 3851 (class 1259 OID 25232)
-- Name: SaleReturnItem_orderItemId_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "SaleReturnItem_orderItemId_idx" ON public."SaleReturnItem" USING btree ("orderItemId");


--
-- TOC entry 3854 (class 1259 OID 25225)
-- Name: SaleReturnItem_saleReturnId_orderItemId_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "SaleReturnItem_saleReturnId_orderItemId_key" ON public."SaleReturnItem" USING btree ("saleReturnId", "orderItemId");


--
-- TOC entry 3845 (class 1259 OID 25231)
-- Name: SaleReturn_orderId_createdAt_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "SaleReturn_orderId_createdAt_idx" ON public."SaleReturn" USING btree ("orderId", "createdAt");


--
-- TOC entry 3846 (class 1259 OID 25229)
-- Name: SaleReturn_organizationId_createdAt_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "SaleReturn_organizationId_createdAt_idx" ON public."SaleReturn" USING btree ("organizationId", "createdAt");


--
-- TOC entry 3849 (class 1259 OID 25224)
-- Name: SaleReturn_refundId_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "SaleReturn_refundId_key" ON public."SaleReturn" USING btree ("refundId");


--
-- TOC entry 3850 (class 1259 OID 25230)
-- Name: SaleReturn_storeId_createdAt_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "SaleReturn_storeId_createdAt_idx" ON public."SaleReturn" USING btree ("storeId", "createdAt");


--
-- TOC entry 3788 (class 1259 OID 24834)
-- Name: Session_sessionToken_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "Session_sessionToken_key" ON public."Session" USING btree ("sessionToken");


--
-- TOC entry 3818 (class 1259 OID 25067)
-- Name: StockTransfer_fromStoreId_createdAt_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "StockTransfer_fromStoreId_createdAt_idx" ON public."StockTransfer" USING btree ("fromStoreId", "createdAt");


--
-- TOC entry 3819 (class 1259 OID 25066)
-- Name: StockTransfer_organizationId_createdAt_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "StockTransfer_organizationId_createdAt_idx" ON public."StockTransfer" USING btree ("organizationId", "createdAt");


--
-- TOC entry 3822 (class 1259 OID 25068)
-- Name: StockTransfer_toStoreId_createdAt_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "StockTransfer_toStoreId_createdAt_idx" ON public."StockTransfer" USING btree ("toStoreId", "createdAt");


--
-- TOC entry 3712 (class 1259 OID 24810)
-- Name: Store_organizationId_active_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "Store_organizationId_active_idx" ON public."Store" USING btree ("organizationId", active);


--
-- TOC entry 3713 (class 1259 OID 24811)
-- Name: Store_organizationId_code_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "Store_organizationId_code_key" ON public."Store" USING btree ("organizationId", code);


--
-- TOC entry 3714 (class 1259 OID 25025)
-- Name: Store_organizationId_id_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "Store_organizationId_id_key" ON public."Store" USING btree ("organizationId", id);


--
-- TOC entry 3955 (class 1259 OID 25923)
-- Name: SubscriptionPayment_organizationId_createdAt_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "SubscriptionPayment_organizationId_createdAt_idx" ON public."SubscriptionPayment" USING btree ("organizationId", "createdAt");


--
-- TOC entry 3956 (class 1259 OID 25922)
-- Name: SubscriptionPayment_organizationId_reference_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "SubscriptionPayment_organizationId_reference_key" ON public."SubscriptionPayment" USING btree ("organizationId", reference);


--
-- TOC entry 3869 (class 1259 OID 25333)
-- Name: SupplierCreditNote_idempotencyKey_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "SupplierCreditNote_idempotencyKey_key" ON public."SupplierCreditNote" USING btree ("idempotencyKey");


--
-- TOC entry 3870 (class 1259 OID 25335)
-- Name: SupplierCreditNote_organizationId_storeId_issuedAt_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "SupplierCreditNote_organizationId_storeId_issuedAt_idx" ON public."SupplierCreditNote" USING btree ("organizationId", "storeId", "issuedAt");


--
-- TOC entry 3871 (class 1259 OID 25334)
-- Name: SupplierCreditNote_organizationId_supplierInvoiceId_creditNoteN; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "SupplierCreditNote_organizationId_supplierInvoiceId_creditNoteN" ON public."SupplierCreditNote" USING btree ("organizationId", "supplierInvoiceId", "creditNoteNumber");


--
-- TOC entry 3874 (class 1259 OID 25336)
-- Name: SupplierCreditNote_supplierInvoiceId_issuedAt_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "SupplierCreditNote_supplierInvoiceId_issuedAt_idx" ON public."SupplierCreditNote" USING btree ("supplierInvoiceId", "issuedAt");


--
-- TOC entry 3924 (class 1259 OID 25718)
-- Name: SupplierFollowUp_organizationId_followUpAt_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "SupplierFollowUp_organizationId_followUpAt_idx" ON public."SupplierFollowUp" USING btree ("organizationId", "followUpAt");


--
-- TOC entry 3925 (class 1259 OID 25717)
-- Name: SupplierFollowUp_organizationId_storeId_purchaseOrderId_contact; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "SupplierFollowUp_organizationId_storeId_purchaseOrderId_contact" ON public."SupplierFollowUp" USING btree ("organizationId", "storeId", "purchaseOrderId", "contactedAt");


--
-- TOC entry 3864 (class 1259 OID 25330)
-- Name: SupplierInvoicePayment_idempotencyKey_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "SupplierInvoicePayment_idempotencyKey_key" ON public."SupplierInvoicePayment" USING btree ("idempotencyKey");


--
-- TOC entry 3865 (class 1259 OID 25331)
-- Name: SupplierInvoicePayment_organizationId_storeId_paidAt_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "SupplierInvoicePayment_organizationId_storeId_paidAt_idx" ON public."SupplierInvoicePayment" USING btree ("organizationId", "storeId", "paidAt");


--
-- TOC entry 3868 (class 1259 OID 25332)
-- Name: SupplierInvoicePayment_supplierInvoiceId_paidAt_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "SupplierInvoicePayment_supplierInvoiceId_paidAt_idx" ON public."SupplierInvoicePayment" USING btree ("supplierInvoiceId", "paidAt");


--
-- TOC entry 3855 (class 1259 OID 26076)
-- Name: SupplierInvoice_invoiceNumber_trgm_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "SupplierInvoice_invoiceNumber_trgm_idx" ON public."SupplierInvoice" USING gin ("invoiceNumber" public.gin_trgm_ops);


--
-- TOC entry 3856 (class 1259 OID 25324)
-- Name: SupplierInvoice_organizationId_id_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "SupplierInvoice_organizationId_id_key" ON public."SupplierInvoice" USING btree ("organizationId", id);


--
-- TOC entry 3857 (class 1259 OID 25325)
-- Name: SupplierInvoice_organizationId_storeId_id_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "SupplierInvoice_organizationId_storeId_id_key" ON public."SupplierInvoice" USING btree ("organizationId", "storeId", id);


--
-- TOC entry 3858 (class 1259 OID 25327)
-- Name: SupplierInvoice_organizationId_storeId_invoiceDate_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "SupplierInvoice_organizationId_storeId_invoiceDate_idx" ON public."SupplierInvoice" USING btree ("organizationId", "storeId", "invoiceDate");


--
-- TOC entry 3859 (class 1259 OID 25323)
-- Name: SupplierInvoice_organizationId_supplierId_invoiceNumber_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "SupplierInvoice_organizationId_supplierId_invoiceNumber_key" ON public."SupplierInvoice" USING btree ("organizationId", "supplierId", "invoiceNumber");


--
-- TOC entry 3862 (class 1259 OID 25329)
-- Name: SupplierInvoice_purchaseOrderId_invoiceDate_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "SupplierInvoice_purchaseOrderId_invoiceDate_idx" ON public."SupplierInvoice" USING btree ("purchaseOrderId", "invoiceDate");


--
-- TOC entry 3863 (class 1259 OID 25328)
-- Name: SupplierInvoice_supplierId_dueDate_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "SupplierInvoice_supplierId_dueDate_idx" ON public."SupplierInvoice" USING btree ("supplierId", "dueDate");


--
-- TOC entry 3830 (class 1259 OID 25117)
-- Name: SupplierReturnItem_purchaseOrderItemId_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "SupplierReturnItem_purchaseOrderItemId_idx" ON public."SupplierReturnItem" USING btree ("purchaseOrderItemId");


--
-- TOC entry 3831 (class 1259 OID 25116)
-- Name: SupplierReturnItem_supplierReturnId_purchaseOrderItemId_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "SupplierReturnItem_supplierReturnId_purchaseOrderItemId_key" ON public."SupplierReturnItem" USING btree ("supplierReturnId", "purchaseOrderItemId");


--
-- TOC entry 3823 (class 1259 OID 25112)
-- Name: SupplierReturn_organizationId_createdAt_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "SupplierReturn_organizationId_createdAt_idx" ON public."SupplierReturn" USING btree ("organizationId", "createdAt");


--
-- TOC entry 3826 (class 1259 OID 25114)
-- Name: SupplierReturn_purchaseOrderId_createdAt_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "SupplierReturn_purchaseOrderId_createdAt_idx" ON public."SupplierReturn" USING btree ("purchaseOrderId", "createdAt");


--
-- TOC entry 3827 (class 1259 OID 25113)
-- Name: SupplierReturn_storeId_createdAt_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "SupplierReturn_storeId_createdAt_idx" ON public."SupplierReturn" USING btree ("storeId", "createdAt");


--
-- TOC entry 3791 (class 1259 OID 26071)
-- Name: Supplier_address_trgm_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "Supplier_address_trgm_idx" ON public."Supplier" USING gin (address public.gin_trgm_ops);


--
-- TOC entry 3792 (class 1259 OID 26067)
-- Name: Supplier_businessName_trgm_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "Supplier_businessName_trgm_idx" ON public."Supplier" USING gin ("businessName" public.gin_trgm_ops);


--
-- TOC entry 3793 (class 1259 OID 26068)
-- Name: Supplier_contactName_trgm_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "Supplier_contactName_trgm_idx" ON public."Supplier" USING gin ("contactName" public.gin_trgm_ops);


--
-- TOC entry 3794 (class 1259 OID 26069)
-- Name: Supplier_email_trgm_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "Supplier_email_trgm_idx" ON public."Supplier" USING gin (email public.gin_trgm_ops);


--
-- TOC entry 3795 (class 1259 OID 24989)
-- Name: Supplier_organizationId_archivedAt_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "Supplier_organizationId_archivedAt_idx" ON public."Supplier" USING btree ("organizationId", "archivedAt");


--
-- TOC entry 3796 (class 1259 OID 24988)
-- Name: Supplier_organizationId_businessName_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "Supplier_organizationId_businessName_idx" ON public."Supplier" USING btree ("organizationId", "businessName");


--
-- TOC entry 3797 (class 1259 OID 24990)
-- Name: Supplier_organizationId_email_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "Supplier_organizationId_email_idx" ON public."Supplier" USING btree ("organizationId", email);


--
-- TOC entry 3798 (class 1259 OID 25026)
-- Name: Supplier_organizationId_id_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "Supplier_organizationId_id_key" ON public."Supplier" USING btree ("organizationId", id);


--
-- TOC entry 3799 (class 1259 OID 24991)
-- Name: Supplier_organizationId_phone_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "Supplier_organizationId_phone_idx" ON public."Supplier" USING btree ("organizationId", phone);


--
-- TOC entry 3800 (class 1259 OID 26070)
-- Name: Supplier_phone_trgm_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "Supplier_phone_trgm_idx" ON public."Supplier" USING gin (phone public.gin_trgm_ops);


--
-- TOC entry 3938 (class 1259 OID 25839)
-- Name: TaxRateSetting_organizationId_component_effectiveFrom_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "TaxRateSetting_organizationId_component_effectiveFrom_idx" ON public."TaxRateSetting" USING btree ("organizationId", component, "effectiveFrom");


--
-- TOC entry 3939 (class 1259 OID 25838)
-- Name: TaxRateSetting_organizationId_component_effectiveFrom_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "TaxRateSetting_organizationId_component_effectiveFrom_key" ON public."TaxRateSetting" USING btree ("organizationId", component, "effectiveFrom");


--
-- TOC entry 3702 (class 1259 OID 24807)
-- Name: User_email_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "User_email_key" ON public."User" USING btree (email);


--
-- TOC entry 3703 (class 1259 OID 26084)
-- Name: User_email_trgm_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "User_email_trgm_idx" ON public."User" USING gin (email public.gin_trgm_ops);


--
-- TOC entry 3704 (class 1259 OID 26083)
-- Name: User_name_trgm_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX "User_name_trgm_idx" ON public."User" USING gin (name public.gin_trgm_ops);


--
-- TOC entry 3789 (class 1259 OID 24836)
-- Name: VerificationToken_identifier_token_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

pg_dump: creating INDEX "public.Refund_storeId_createdAt_idx"
pg_dump: creating INDEX "public.RegisterShift_one_open_per_register_key"
pg_dump: creating INDEX "public.RegisterShift_organizationId_openedAt_idx"
pg_dump: creating INDEX "public.RegisterShift_registerId_openedAt_idx"
pg_dump: creating INDEX "public.RegisterShift_storeId_openedAt_idx"
pg_dump: creating INDEX "public.SaleReturnItem_orderItemId_idx"
pg_dump: creating INDEX "public.SaleReturnItem_saleReturnId_orderItemId_key"
pg_dump: creating INDEX "public.SaleReturn_orderId_createdAt_idx"
pg_dump: creating INDEX "public.SaleReturn_organizationId_createdAt_idx"
pg_dump: creating INDEX "public.SaleReturn_refundId_key"
pg_dump: creating INDEX "public.SaleReturn_storeId_createdAt_idx"
pg_dump: creating INDEX "public.Session_sessionToken_key"
pg_dump: creating INDEX "public.StockTransfer_fromStoreId_createdAt_idx"
pg_dump: creating INDEX "public.StockTransfer_organizationId_createdAt_idx"
pg_dump: creating INDEX "public.StockTransfer_toStoreId_createdAt_idx"
pg_dump: creating INDEX "public.Store_organizationId_active_idx"
pg_dump: creating INDEX "public.Store_organizationId_code_key"
pg_dump: creating INDEX "public.Store_organizationId_id_key"
pg_dump: creating INDEX "public.SubscriptionPayment_organizationId_createdAt_idx"
pg_dump: creating INDEX "public.SubscriptionPayment_organizationId_reference_key"
pg_dump: creating INDEX "public.SupplierCreditNote_idempotencyKey_key"
pg_dump: creating INDEX "public.SupplierCreditNote_organizationId_storeId_issuedAt_idx"
pg_dump: creating INDEX "public.SupplierCreditNote_organizationId_supplierInvoiceId_creditNoteN"
pg_dump: creating INDEX "public.SupplierCreditNote_supplierInvoiceId_issuedAt_idx"
pg_dump: creating INDEX "public.SupplierFollowUp_organizationId_followUpAt_idx"
pg_dump: creating INDEX "public.SupplierFollowUp_organizationId_storeId_purchaseOrderId_contact"
pg_dump: creating INDEX "public.SupplierInvoicePayment_idempotencyKey_key"
pg_dump: creating INDEX "public.SupplierInvoicePayment_organizationId_storeId_paidAt_idx"
pg_dump: creating INDEX "public.SupplierInvoicePayment_supplierInvoiceId_paidAt_idx"
pg_dump: creating INDEX "public.SupplierInvoice_invoiceNumber_trgm_idx"
pg_dump: creating INDEX "public.SupplierInvoice_organizationId_id_key"
pg_dump: creating INDEX "public.SupplierInvoice_organizationId_storeId_id_key"
pg_dump: creating INDEX "public.SupplierInvoice_organizationId_storeId_invoiceDate_idx"
pg_dump: creating INDEX "public.SupplierInvoice_organizationId_supplierId_invoiceNumber_key"
pg_dump: creating INDEX "public.SupplierInvoice_purchaseOrderId_invoiceDate_idx"
pg_dump: creating INDEX "public.SupplierInvoice_supplierId_dueDate_idx"
pg_dump: creating INDEX "public.SupplierReturnItem_purchaseOrderItemId_idx"
pg_dump: creating INDEX "public.SupplierReturnItem_supplierReturnId_purchaseOrderItemId_key"
pg_dump: creating INDEX "public.SupplierReturn_organizationId_createdAt_idx"
pg_dump: creating INDEX "public.SupplierReturn_purchaseOrderId_createdAt_idx"
pg_dump: creating INDEX "public.SupplierReturn_storeId_createdAt_idx"
pg_dump: creating INDEX "public.Supplier_address_trgm_idx"
pg_dump: creating INDEX "public.Supplier_businessName_trgm_idx"
pg_dump: creating INDEX "public.Supplier_contactName_trgm_idx"
pg_dump: creating INDEX "public.Supplier_email_trgm_idx"
pg_dump: creating INDEX "public.Supplier_organizationId_archivedAt_idx"
pg_dump: creating INDEX "public.Supplier_organizationId_businessName_idx"
pg_dump: creating INDEX "public.Supplier_organizationId_email_idx"
pg_dump: creating INDEX "public.Supplier_organizationId_id_key"
pg_dump: creating INDEX "public.Supplier_organizationId_phone_idx"
pg_dump: creating INDEX "public.Supplier_phone_trgm_idx"
pg_dump: creating INDEX "public.TaxRateSetting_organizationId_component_effectiveFrom_idx"
pg_dump: creating INDEX "public.TaxRateSetting_organizationId_component_effectiveFrom_key"
pg_dump: creating INDEX "public.User_email_key"
pg_dump: creating INDEX "public.User_email_trgm_idx"
pg_dump: creating INDEX "public.User_name_trgm_idx"
pg_dump: creating INDEX "public.VerificationToken_identifier_token_key"
pg_dump: creating INDEX "public.VerificationToken_token_key"
pg_dump: creating INDEX "public.notifications_inbox_idx"
pg_dump: creating FK CONSTRAINT "public.Account Account_userId_fkey"
pg_dump: creating FK CONSTRAINT "public.AuditLog AuditLog_actorId_fkey"
pg_dump: creating FK CONSTRAINT "public.AuditLog AuditLog_organizationId_fkey"
pg_dump: creating FK CONSTRAINT "public.AuthToken AuthToken_userId_fkey"
pg_dump: creating FK CONSTRAINT "public.Category Category_organizationId_fkey"
pg_dump: creating FK CONSTRAINT "public.CustomerLoyaltyTransaction 
CustomerLoyaltyTransaction_organizationId_customerId_fkey"
pg_dump: creating FK CONSTRAINT "public.CustomerLoyaltyTransaction CustomerLoyaltyTransaction_organizationId_fkey"
pg_dump: creating FK CONSTRAINT "public.CustomerLoyaltyTransaction 
CustomerLoyaltyTransaction_organizationId_orderId_fkey"
pg_dump: creating FK CONSTRAINT "public.CustomerLoyaltyTransaction 
CustomerLoyaltyTransaction_organizationId_refundId_fkey"
CREATE UNIQUE INDEX "VerificationToken_identifier_token_key" ON public."VerificationToken" USING btree (identifier, token);


--
-- TOC entry 3790 (class 1259 OID 24835)
-- Name: VerificationToken_token_key; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE UNIQUE INDEX "VerificationToken_token_key" ON public."VerificationToken" USING btree (token);


--
-- TOC entry 3937 (class 1259 OID 25782)
-- Name: notifications_inbox_idx; Type: INDEX; Schema: public; Owner: saleserp_app
--

CREATE INDEX notifications_inbox_idx ON public."InAppNotification" USING btree ("organizationId", "storeId", "membershipId", "readAt", "createdAt");


--
-- TOC entry 3988 (class 2606 OID 24957)
-- Name: Account Account_userId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."Account"
    ADD CONSTRAINT "Account_userId_fkey" FOREIGN KEY ("userId") REFERENCES public."User"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 3986 (class 2606 OID 24952)
pg_dump: creating FK CONSTRAINT "public.Customer Customer_organizationId_fkey"
pg_dump: creating FK CONSTRAINT "public.EmployeeInvitation EmployeeInvitation_invitedById_fkey"
pg_dump: creating FK CONSTRAINT "public.EmployeeInvitation EmployeeInvitation_organizationId_fkey"
pg_dump: creating FK CONSTRAINT "public.GiftCardTransaction GiftCardTransaction_orderId_fkey"
pg_dump: creating FK CONSTRAINT "public.GiftCardTransaction GiftCardTransaction_organizationId_fkey"
pg_dump: creating FK CONSTRAINT "public.GiftCardTransaction GiftCardTransaction_organizationId_giftCardId_fkey"
pg_dump: creating FK CONSTRAINT "public.GiftCardTransaction GiftCardTransaction_refundId_fkey"
pg_dump: creating FK CONSTRAINT "public.GiftCard GiftCard_organizationId_fkey"
pg_dump: creating FK CONSTRAINT "public.InAppNotification InAppNotification_organizationId_fkey"
pg_dump: creating FK CONSTRAINT "public.InAppNotification InAppNotification_organizationId_membershipId_fkey"
pg_dump: creating FK CONSTRAINT "public.InAppNotification InAppNotification_organizationId_storeId_fkey"
pg_dump: creating FK CONSTRAINT "public.InventoryLevel InventoryLevel_organizationId_fkey"
-- Name: AuditLog AuditLog_actorId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."AuditLog"
    ADD CONSTRAINT "AuditLog_actorId_fkey" FOREIGN KEY ("actorId") REFERENCES public."User"(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- TOC entry 3987 (class 2606 OID 24947)
-- Name: AuditLog AuditLog_organizationId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."AuditLog"
    ADD CONSTRAINT "AuditLog_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES public."Organization"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4066 (class 2606 OID 25757)
-- Name: AuthToken AuthToken_userId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."AuthToken"
    ADD CONSTRAINT "AuthToken_userId_fkey" FOREIGN KEY ("userId") REFERENCES public."User"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 3964 (class 2606 OID 24852)
-- Name: Category Category_organizationId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."Category"
    ADD CONSTRAINT "Category_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES public."Organization"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4050 (class 2606 OID 25593)
-- Name: CustomerLoyaltyTransaction CustomerLoyaltyTransaction_organizationId_customerId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."CustomerLoyaltyTransaction"
    ADD CONSTRAINT "CustomerLoyaltyTransaction_organizationId_customerId_fkey" FOREIGN KEY ("organizationId", "customerId") REFERENCES public."Customer"("organizationId", id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4051 (class 2606 OID 25588)
-- Name: CustomerLoyaltyTransaction CustomerLoyaltyTransaction_organizationId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."CustomerLoyaltyTransaction"
    ADD CONSTRAINT "CustomerLoyaltyTransaction_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES public."Organization"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4052 (class 2606 OID 25598)
-- Name: CustomerLoyaltyTransaction CustomerLoyaltyTransaction_organizationId_orderId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."CustomerLoyaltyTransaction"
    ADD CONSTRAINT "CustomerLoyaltyTransaction_organizationId_orderId_fkey" FOREIGN KEY ("organizationId", "orderId") REFERENCES public."Order"("organizationId", id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4053 (class 2606 OID 25603)
-- Name: CustomerLoyaltyTransaction CustomerLoyaltyTransaction_organizationId_refundId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."CustomerLoyaltyTransaction"
    ADD CONSTRAINT "CustomerLoyaltyTransaction_organizationId_refundId_fkey" FOREIGN KEY ("organizationId", "refundId") REFERENCES public."Refund"("organizationId", id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 3975 (class 2606 OID 24907)
-- Name: Customer Customer_organizationId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."Customer"
    ADD CONSTRAINT "Customer_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES public."Organization"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4071 (class 2606 OID 25861)
-- Name: EmployeeInvitation EmployeeInvitation_invitedById_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."EmployeeInvitation"
    ADD CONSTRAINT "EmployeeInvitation_invitedById_fkey" FOREIGN KEY ("invitedById") REFERENCES public."User"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4072 (class 2606 OID 25856)
-- Name: EmployeeInvitation EmployeeInvitation_organizationId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."EmployeeInvitation"
    ADD CONSTRAINT "EmployeeInvitation_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES public."Organization"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4055 (class 2606 OID 25655)
-- Name: GiftCardTransaction GiftCardTransaction_orderId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."GiftCardTransaction"
    ADD CONSTRAINT "GiftCardTransaction_orderId_fkey" FOREIGN KEY ("organizationId", "orderId") REFERENCES public."Order"("organizationId", id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4056 (class 2606 OID 25645)
-- Name: GiftCardTransaction GiftCardTransaction_organizationId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."GiftCardTransaction"
    ADD CONSTRAINT "GiftCardTransaction_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES public."Organization"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4057 (class 2606 OID 25650)
-- Name: GiftCardTransaction GiftCardTransaction_organizationId_giftCardId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."GiftCardTransaction"
    ADD CONSTRAINT "GiftCardTransaction_organizationId_giftCardId_fkey" FOREIGN KEY ("organizationId", "giftCardId") REFERENCES public."GiftCard"("organizationId", id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4058 (class 2606 OID 25660)
-- Name: GiftCardTransaction GiftCardTransaction_refundId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."GiftCardTransaction"
    ADD CONSTRAINT "GiftCardTransaction_refundId_fkey" FOREIGN KEY ("organizationId", "refundId") REFERENCES public."Refund"("organizationId", id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4054 (class 2606 OID 25640)
-- Name: GiftCard GiftCard_organizationId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."GiftCard"
    ADD CONSTRAINT "GiftCard_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES public."Organization"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4067 (class 2606 OID 25784)
-- Name: InAppNotification InAppNotification_organizationId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."InAppNotification"
    ADD CONSTRAINT "InAppNotification_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES public."Organization"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4068 (class 2606 OID 25794)
-- Name: InAppNotification InAppNotification_organizationId_membershipId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."InAppNotification"
    ADD CONSTRAINT "InAppNotification_organizationId_membershipId_fkey" FOREIGN KEY ("organizationId", "membershipId") REFERENCES public."OrganizationMembership"("organizationId", id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4069 (class 2606 OID 25789)
-- Name: InAppNotification InAppNotification_organizationId_storeId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."InAppNotification"
    ADD CONSTRAINT "InAppNotification_organizationId_storeId_fkey" FOREIGN KEY ("organizationId", "storeId") REFERENCES public."Store"("organizationId", id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 3968 (class 2606 OID 24872)
-- Name: InventoryLevel InventoryLevel_organizationId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."InventoryLevel"
    ADD CONSTRAINT "InventoryLevel_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES public."Organization"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 3969 (class 2606 OID 24877)
-- Name: InventoryLevel InventoryLevel_storeId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."InventoryLevel"
    ADD CONSTRAINT "InventoryLevel_storeId_fkey" FOREIGN KEY ("storeId") REFERENCES public."Store"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 3970 (class 2606 OID 24882)
-- Name: InventoryLevel InventoryLevel_variantId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."InventoryLevel"
    ADD CONSTRAINT "InventoryLevel_variantId_fkey" FOREIGN KEY ("variantId") REFERENCES public."ProductVariant"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 3971 (class 2606 OID 24902)
-- Name: InventoryMovement InventoryMovement_createdById_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."InventoryMovement"
    ADD CONSTRAINT "InventoryMovement_createdById_fkey" FOREIGN KEY ("createdById") REFERENCES public."User"(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- TOC entry 3972 (class 2606 OID 24887)
-- Name: InventoryMovement InventoryMovement_organizationId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."InventoryMovement"
    ADD CONSTRAINT "InventoryMovement_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES public."Organization"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 3973 (class 2606 OID 24892)
-- Name: InventoryMovement InventoryMovement_storeId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."InventoryMovement"
    ADD CONSTRAINT "InventoryMovement_storeId_fkey" FOREIGN KEY ("storeId") REFERENCES public."Store"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 3974 (class 2606 OID 24897)
-- Name: InventoryMovement InventoryMovement_variantId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."InventoryMovement"
    ADD CONSTRAINT "InventoryMovement_variantId_fkey" FOREIGN KEY ("variantId") REFERENCES public."ProductVariant"(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4039 (class 2606 OID 25433)
-- Name: InventoryReservation InventoryReservation_organizationId_storeId_orderId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."InventoryReservation"
    ADD CONSTRAINT "InventoryReservation_organizationId_storeId_orderId_fkey" FOREIGN KEY ("organizationId", "storeId", "orderId") REFERENCES public."Order"("organizationId", "storeId", id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4040 (class 2606 OID 25438)
-- Name: InventoryReservation InventoryReservation_storeId_variantId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."InventoryReservation"
    ADD CONSTRAINT "InventoryReservation_storeId_variantId_fkey" FOREIGN KEY ("storeId", "variantId") REFERENCES public."InventoryLevel"("storeId", "variantId") ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4041 (class 2606 OID 25443)
-- Name: InventoryReservation InventoryReservation_variantId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."InventoryReservation"
    ADD CONSTRAINT "InventoryReservation_variantId_fkey" FOREIGN KEY ("variantId") REFERENCES public."ProductVariant"(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
pg_dump: creating FK CONSTRAINT "public.InventoryLevel InventoryLevel_storeId_fkey"
pg_dump: creating FK CONSTRAINT "public.InventoryLevel InventoryLevel_variantId_fkey"
pg_dump: creating FK CONSTRAINT "public.InventoryMovement InventoryMovement_createdById_fkey"
pg_dump: creating FK CONSTRAINT "public.InventoryMovement InventoryMovement_organizationId_fkey"
pg_dump: creating FK CONSTRAINT "public.InventoryMovement InventoryMovement_storeId_fkey"
pg_dump: creating FK CONSTRAINT "public.InventoryMovement InventoryMovement_variantId_fkey"
pg_dump: creating FK CONSTRAINT "public.InventoryReservation InventoryReservation_organizationId_storeId_orderId_fkey"
pg_dump: creating FK CONSTRAINT "public.InventoryReservation InventoryReservation_storeId_variantId_fkey"
pg_dump: creating FK CONSTRAINT "public.InventoryReservation InventoryReservation_variantId_fkey"
pg_dump: creating FK CONSTRAINT "public.OrderItem OrderItem_orderId_fkey"
pg_dump: creating FK CONSTRAINT "public.OrderItem OrderItem_variantId_fkey"
pg_dump: creating FK CONSTRAINT "public.Order Order_createdById_fkey"
pg_dump: creating FK CONSTRAINT "public.Order Order_customerId_fkey"
pg_dump: creating FK CONSTRAINT "public.Order Order_organizationId_fkey"
pg_dump: creating FK CONSTRAINT "public.Order Order_organizationId_giftCardId_fkey"
pg_dump: creating FK CONSTRAINT "public.Order Order_organizationId_promotionId_fkey"
pg_dump: creating FK CONSTRAINT "public.Order Order_registerShiftId_fkey"
pg_dump: creating FK CONSTRAINT "public.Order Order_storeId_fkey"
pg_dump: creating FK CONSTRAINT "public.OrganizationMembership OrganizationMembership_organizationId_fkey"
pg_dump: creating FK CONSTRAINT "public.OrganizationMembership OrganizationMembership_userId_fkey"
pg_dump: creating FK CONSTRAINT "public.OrganizationStoreAssignment 
OrganizationStoreAssignment_organizationId_membershipId_fkey"
pg_dump: creating FK CONSTRAINT "public.OrganizationStoreAssignment 
OrganizationStoreAssignment_organizationId_storeId_fkey"
pg_dump: creating FK CONSTRAINT "public.OrganizationSubscription OrganizationSubscription_organizationId_fkey"
pg_dump: creating FK CONSTRAINT "public.OrganizationSubscription OrganizationSubscription_packageId_fkey"
pg_dump: creating FK CONSTRAINT "public.Payment Payment_orderId_fkey"
pg_dump: creating FK CONSTRAINT "public.PlatformAdmin PlatformAdmin_userId_fkey"
pg_dump: creating FK CONSTRAINT "public.PlatformAuditEvent PlatformAuditEvent_actorId_fkey"
pg_dump: creating FK CONSTRAINT "public.PosRegisterAssignment PosRegisterAssignment_organizationId_membershipId_fkey"
pg_dump: creating FK CONSTRAINT "public.PosRegisterAssignment 
PosRegisterAssignment_organizationId_storeId_registerId_fkey"
pg_dump: creating FK CONSTRAINT "public.PosRegister PosRegister_organizationId_fkey"
pg_dump: creating FK CONSTRAINT "public.PosRegister PosRegister_organizationId_storeId_fkey"
pg_dump: creating FK CONSTRAINT "public.ProductOption ProductOption_organizationId_fkey"
pg_dump: creating FK CONSTRAINT "public.ProductVariantOption ProductVariantOption_organizationId_optionId_fkey"
pg_dump: creating FK CONSTRAINT "public.ProductVariantOption ProductVariantOption_organizationId_variantId_fkey"
pg_dump: creating FK CONSTRAINT "public.ProductVariant ProductVariant_organizationId_productId_fkey"
pg_dump: creating FK CONSTRAINT "public.Product Product_categoryId_fkey"
pg_dump: creating FK CONSTRAINT "public.Product Product_organizationId_fkey"
pg_dump: creating FK CONSTRAINT "public.PromotionProduct PromotionProduct_organizationId_fkey"
pg_dump: creating FK CONSTRAINT "public.PromotionProduct PromotionProduct_organizationId_productId_fkey"
pg_dump: creating FK CONSTRAINT "public.PromotionProduct PromotionProduct_organizationId_promotionId_fkey"
pg_dump: creating FK CONSTRAINT "public.Promotion Promotion_organizationId_fkey"
pg_dump: creating FK CONSTRAINT "public.PurchaseOrderItem PurchaseOrderItem_purchaseOrderId_fkey"
pg_dump: creating FK CONSTRAINT "public.PurchaseOrderItem PurchaseOrderItem_variantId_fkey"
pg_dump: creating FK CONSTRAINT "public.PurchaseOrder PurchaseOrder_organizationId_fkey"
pg_dump: creating FK CONSTRAINT "public.PurchaseOrder PurchaseOrder_storeId_fkey"
pg_dump: creating FK CONSTRAINT "public.PurchaseOrder PurchaseOrder_supplierId_fkey"
pg_dump: creating FK CONSTRAINT "public.Refund Refund_createdById_fkey"
pg_dump: creating FK CONSTRAINT "public.Refund Refund_orderId_fkey"
pg_dump: creating FK CONSTRAINT "public.Refund Refund_organizationId_fkey"
pg_dump: creating FK CONSTRAINT "public.Refund Refund_registerShiftId_fkey"
pg_dump: creating FK CONSTRAINT "public.Refund Refund_storeId_fkey"
pg_dump: creating FK CONSTRAINT "public.RegisterShift RegisterShift_closedById_fkey"
pg_dump: creating FK CONSTRAINT "public.RegisterShift RegisterShift_openedById_fkey"
pg_dump: creating FK CONSTRAINT "public.RegisterShift RegisterShift_organizationId_fkey"
pg_dump: creating FK CONSTRAINT "public.RegisterShift RegisterShift_organizationId_storeId_registerId_fkey"
pg_dump: creating FK CONSTRAINT "public.RegisterShift RegisterShift_storeId_fkey"
pg_dump: creating FK CONSTRAINT "public.SaleReturnItem SaleReturnItem_orderItemId_fkey"
pg_dump: creating FK CONSTRAINT "public.SaleReturnItem SaleReturnItem_saleReturnId_fkey"
pg_dump: creating FK CONSTRAINT "public.SaleReturn SaleReturn_createdById_fkey"
pg_dump: creating FK CONSTRAINT "public.SaleReturn SaleReturn_orderId_fkey"
pg_dump: creating FK CONSTRAINT "public.SaleReturn SaleReturn_organizationId_fkey"
pg_dump: creating FK CONSTRAINT "public.SaleReturn SaleReturn_refundId_fkey"
pg_dump: creating FK CONSTRAINT "public.SaleReturn SaleReturn_storeId_fkey"
pg_dump: creating FK CONSTRAINT "public.Session Session_userId_fkey"
pg_dump: creating FK CONSTRAINT "public.StockTransfer StockTransfer_createdById_fkey"
pg_dump: creating FK CONSTRAINT "public.StockTransfer StockTransfer_fromStoreId_fkey"
pg_dump: creating FK CONSTRAINT "public.StockTransfer StockTransfer_organizationId_fkey"
pg_dump: creating FK CONSTRAINT "public.StockTransfer StockTransfer_toStoreId_fkey"
pg_dump: creating FK CONSTRAINT "public.StockTransfer StockTransfer_variantId_fkey"
pg_dump: creating FK CONSTRAINT "public.Store Store_organizationId_fkey"
pg_dump: creating FK CONSTRAINT "public.SubscriptionPayment SubscriptionPayment_activatedById_fkey"
pg_dump: creating FK CONSTRAINT "public.SubscriptionPayment SubscriptionPayment_organizationId_fkey"
pg_dump: creating FK CONSTRAINT "public.SubscriptionPayment SubscriptionPayment_packageId_fkey"
pg_dump: creating FK CONSTRAINT "public.SubscriptionPayment SubscriptionPayment_recordedById_fkey"
pg_dump: creating FK CONSTRAINT "public.SubscriptionPayment SubscriptionPayment_voidedById_fkey"
pg_dump: creating FK CONSTRAINT "public.SupplierCreditNote SupplierCreditNote_createdById_fkey"
pg_dump: creating FK CONSTRAINT "public.SupplierCreditNote SupplierCreditNote_organizationId_fkey"
pg_dump: creating FK CONSTRAINT "public.SupplierCreditNote SupplierCreditNote_storeId_fkey"
pg_dump: creating FK CONSTRAINT "public.SupplierCreditNote SupplierCreditNote_supplierInvoiceId_fkey"
pg_dump: creating FK CONSTRAINT "public.SupplierFollowUp SupplierFollowUp_createdById_fkey"
pg_dump: creating FK CONSTRAINT "public.SupplierFollowUp SupplierFollowUp_organizationId_fkey"
pg_dump: creating FK CONSTRAINT "public.SupplierFollowUp SupplierFollowUp_organizationId_storeId_fkey"
pg_dump: creating FK CONSTRAINT "public.SupplierFollowUp SupplierFollowUp_organizationId_storeId_purchaseOrderId_fkey"
pg_dump: creating FK CONSTRAINT "public.SupplierInvoicePayment SupplierInvoicePayment_createdById_fkey"
pg_dump: creating FK CONSTRAINT "public.SupplierInvoicePayment SupplierInvoicePayment_organizationId_fkey"
pg_dump: creating FK CONSTRAINT "public.SupplierInvoicePayment SupplierInvoicePayment_storeId_fkey"
pg_dump: creating FK CONSTRAINT "public.SupplierInvoicePayment SupplierInvoicePayment_supplierInvoiceId_fkey"
pg_dump: creating FK CONSTRAINT "public.SupplierInvoice SupplierInvoice_createdById_fkey"
pg_dump: creating FK CONSTRAINT "public.SupplierInvoice SupplierInvoice_organizationId_fkey"
pg_dump: creating FK CONSTRAINT "public.SupplierInvoice SupplierInvoice_purchaseOrderId_fkey"
pg_dump: creating FK CONSTRAINT "public.SupplierInvoice SupplierInvoice_storeId_fkey"
pg_dump: creating FK CONSTRAINT "public.SupplierInvoice SupplierInvoice_supplierId_fkey"
pg_dump: creating FK CONSTRAINT "public.SupplierReturnItem SupplierReturnItem_purchaseOrderItemId_fkey"
pg_dump: creating FK CONSTRAINT "public.SupplierReturnItem SupplierReturnItem_supplierReturnId_fkey"
pg_dump: creating FK CONSTRAINT "public.SupplierReturn SupplierReturn_createdById_fkey"
pg_dump: creating FK CONSTRAINT "public.SupplierReturn SupplierReturn_organizationId_fkey"
pg_dump: creating FK CONSTRAINT "public.SupplierReturn SupplierReturn_purchaseOrderId_fkey"
pg_dump: creating FK CONSTRAINT "public.SupplierReturn SupplierReturn_storeId_fkey"
pg_dump: creating FK CONSTRAINT "public.Supplier Supplier_organizationId_fkey"
pg_dump: creating FK CONSTRAINT "public.TaxRateSetting TaxRateSetting_organizationId_fkey"
pg_dump: creating ACL "SCHEMA public"
-- TOC entry 3983 (class 2606 OID 24932)
-- Name: OrderItem OrderItem_orderId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."OrderItem"
    ADD CONSTRAINT "OrderItem_orderId_fkey" FOREIGN KEY ("orderId") REFERENCES public."Order"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 3984 (class 2606 OID 24937)
-- Name: OrderItem OrderItem_variantId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."OrderItem"
    ADD CONSTRAINT "OrderItem_variantId_fkey" FOREIGN KEY ("variantId") REFERENCES public."ProductVariant"(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- TOC entry 3976 (class 2606 OID 24927)
-- Name: Order Order_createdById_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."Order"
    ADD CONSTRAINT "Order_createdById_fkey" FOREIGN KEY ("createdById") REFERENCES public."User"(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- TOC entry 3977 (class 2606 OID 24922)
-- Name: Order Order_customerId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."Order"
    ADD CONSTRAINT "Order_customerId_fkey" FOREIGN KEY ("customerId") REFERENCES public."Customer"(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- TOC entry 3978 (class 2606 OID 24912)
-- Name: Order Order_organizationId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."Order"
    ADD CONSTRAINT "Order_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES public."Organization"(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 3979 (class 2606 OID 25665)
-- Name: Order Order_organizationId_giftCardId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."Order"
    ADD CONSTRAINT "Order_organizationId_giftCardId_fkey" FOREIGN KEY ("organizationId", "giftCardId") REFERENCES public."GiftCard"("organizationId", id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 3980 (class 2606 OID 25556)
-- Name: Order Order_organizationId_promotionId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."Order"
    ADD CONSTRAINT "Order_organizationId_promotionId_fkey" FOREIGN KEY ("organizationId", "promotionId") REFERENCES public."Promotion"("organizationId", id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 3981 (class 2606 OID 25188)
-- Name: Order Order_registerShiftId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."Order"
    ADD CONSTRAINT "Order_registerShiftId_fkey" FOREIGN KEY ("registerShiftId") REFERENCES public."RegisterShift"(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 3982 (class 2606 OID 24917)
-- Name: Order Order_storeId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."Order"
    ADD CONSTRAINT "Order_storeId_fkey" FOREIGN KEY ("storeId") REFERENCES public."Store"(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 3961 (class 2606 OID 24837)
-- Name: OrganizationMembership OrganizationMembership_organizationId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."OrganizationMembership"
    ADD CONSTRAINT "OrganizationMembership_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES public."Organization"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 3962 (class 2606 OID 24842)
-- Name: OrganizationMembership OrganizationMembership_userId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."OrganizationMembership"
    ADD CONSTRAINT "OrganizationMembership_userId_fkey" FOREIGN KEY ("userId") REFERENCES public."User"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4037 (class 2606 OID 25412)
-- Name: OrganizationStoreAssignment OrganizationStoreAssignment_organizationId_membershipId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."OrganizationStoreAssignment"
    ADD CONSTRAINT "OrganizationStoreAssignment_organizationId_membershipId_fkey" FOREIGN KEY ("organizationId", "membershipId") REFERENCES public."OrganizationMembership"("organizationId", id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4038 (class 2606 OID 25417)
-- Name: OrganizationStoreAssignment OrganizationStoreAssignment_organizationId_storeId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."OrganizationStoreAssignment"
    ADD CONSTRAINT "OrganizationStoreAssignment_organizationId_storeId_fkey" FOREIGN KEY ("organizationId", "storeId") REFERENCES public."Store"("organizationId", id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4080 (class 2606 OID 25957)
-- Name: OrganizationSubscription OrganizationSubscription_organizationId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."OrganizationSubscription"
    ADD CONSTRAINT "OrganizationSubscription_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES public."Organization"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4081 (class 2606 OID 25962)
-- Name: OrganizationSubscription OrganizationSubscription_packageId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."OrganizationSubscription"
    ADD CONSTRAINT "OrganizationSubscription_packageId_fkey" FOREIGN KEY ("packageId") REFERENCES public."SubscriptionPackage"(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 3985 (class 2606 OID 24942)
-- Name: Payment Payment_orderId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."Payment"
    ADD CONSTRAINT "Payment_orderId_fkey" FOREIGN KEY ("orderId") REFERENCES public."Order"(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4073 (class 2606 OID 25884)
-- Name: PlatformAdmin PlatformAdmin_userId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."PlatformAdmin"
    ADD CONSTRAINT "PlatformAdmin_userId_fkey" FOREIGN KEY ("userId") REFERENCES public."User"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4074 (class 2606 OID 25889)
-- Name: PlatformAuditEvent PlatformAuditEvent_actorId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."PlatformAuditEvent"
    ADD CONSTRAINT "PlatformAuditEvent_actorId_fkey" FOREIGN KEY ("actorId") REFERENCES public."PlatformAdmin"("userId") ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4044 (class 2606 OID 25480)
-- Name: PosRegisterAssignment PosRegisterAssignment_organizationId_membershipId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."PosRegisterAssignment"
    ADD CONSTRAINT "PosRegisterAssignment_organizationId_membershipId_fkey" FOREIGN KEY ("organizationId", "membershipId") REFERENCES public."OrganizationMembership"("organizationId", id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4045 (class 2606 OID 25485)
-- Name: PosRegisterAssignment PosRegisterAssignment_organizationId_storeId_registerId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."PosRegisterAssignment"
    ADD CONSTRAINT "PosRegisterAssignment_organizationId_storeId_registerId_fkey" FOREIGN KEY ("organizationId", "storeId", "registerId") REFERENCES public."PosRegister"("organizationId", "storeId", id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4042 (class 2606 OID 25461)
-- Name: PosRegister PosRegister_organizationId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."PosRegister"
    ADD CONSTRAINT "PosRegister_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES public."Organization"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4043 (class 2606 OID 25466)
-- Name: PosRegister PosRegister_organizationId_storeId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."PosRegister"
    ADD CONSTRAINT "PosRegister_organizationId_storeId_fkey" FOREIGN KEY ("organizationId", "storeId") REFERENCES public."Store"("organizationId", id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4046 (class 2606 OID 25509)
-- Name: ProductOption ProductOption_organizationId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."ProductOption"
    ADD CONSTRAINT "ProductOption_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES public."Organization"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4047 (class 2606 OID 25527)
-- Name: ProductVariantOption ProductVariantOption_organizationId_optionId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."ProductVariantOption"
    ADD CONSTRAINT "ProductVariantOption_organizationId_optionId_fkey" FOREIGN KEY ("organizationId", "optionId") REFERENCES public."ProductOption"("organizationId", id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4048 (class 2606 OID 25522)
-- Name: ProductVariantOption ProductVariantOption_organizationId_variantId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."ProductVariantOption"
    ADD CONSTRAINT "ProductVariantOption_organizationId_variantId_fkey" FOREIGN KEY ("organizationId", "variantId") REFERENCES public."ProductVariant"("organizationId", id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 3967 (class 2606 OID 24974)
-- Name: ProductVariant ProductVariant_organizationId_productId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."ProductVariant"
    ADD CONSTRAINT "ProductVariant_organizationId_productId_fkey" FOREIGN KEY ("organizationId", "productId") REFERENCES public."Product"("organizationId", id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 3965 (class 2606 OID 24862)
-- Name: Product Product_categoryId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."Product"
    ADD CONSTRAINT "Product_categoryId_fkey" FOREIGN KEY ("categoryId") REFERENCES public."Category"(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- TOC entry 3966 (class 2606 OID 24857)
-- Name: Product Product_organizationId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."Product"
    ADD CONSTRAINT "Product_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES public."Organization"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4059 (class 2606 OID 25684)
-- Name: PromotionProduct PromotionProduct_organizationId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."PromotionProduct"
    ADD CONSTRAINT "PromotionProduct_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES public."Organization"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4060 (class 2606 OID 25694)
-- Name: PromotionProduct PromotionProduct_organizationId_productId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."PromotionProduct"
    ADD CONSTRAINT "PromotionProduct_organizationId_productId_fkey" FOREIGN KEY ("organizationId", "productId") REFERENCES public."Product"("organizationId", id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4061 (class 2606 OID 25689)
-- Name: PromotionProduct PromotionProduct_organizationId_promotionId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."PromotionProduct"
    ADD CONSTRAINT "PromotionProduct_organizationId_promotionId_fkey" FOREIGN KEY ("organizationId", "promotionId") REFERENCES public."Promotion"("organizationId", id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4049 (class 2606 OID 25550)
-- Name: Promotion Promotion_organizationId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."Promotion"
    ADD CONSTRAINT "Promotion_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES public."Organization"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 3994 (class 2606 OID 25046)
-- Name: PurchaseOrderItem PurchaseOrderItem_purchaseOrderId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."PurchaseOrderItem"
    ADD CONSTRAINT "PurchaseOrderItem_purchaseOrderId_fkey" FOREIGN KEY ("purchaseOrderId") REFERENCES public."PurchaseOrder"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 3995 (class 2606 OID 25051)
-- Name: PurchaseOrderItem PurchaseOrderItem_variantId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."PurchaseOrderItem"
    ADD CONSTRAINT "PurchaseOrderItem_variantId_fkey" FOREIGN KEY ("variantId") REFERENCES public."ProductVariant"(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 3991 (class 2606 OID 25031)
-- Name: PurchaseOrder PurchaseOrder_organizationId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."PurchaseOrder"
    ADD CONSTRAINT "PurchaseOrder_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES public."Organization"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 3992 (class 2606 OID 25036)
-- Name: PurchaseOrder PurchaseOrder_storeId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."PurchaseOrder"
    ADD CONSTRAINT "PurchaseOrder_storeId_fkey" FOREIGN KEY ("organizationId", "storeId") REFERENCES public."Store"("organizationId", id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 3993 (class 2606 OID 25041)
-- Name: PurchaseOrder PurchaseOrder_supplierId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."PurchaseOrder"
    ADD CONSTRAINT "PurchaseOrder_supplierId_fkey" FOREIGN KEY ("organizationId", "supplierId") REFERENCES public."Supplier"("organizationId", id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4012 (class 2606 OID 25253)
-- Name: Refund Refund_createdById_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."Refund"
    ADD CONSTRAINT "Refund_createdById_fkey" FOREIGN KEY ("createdById") REFERENCES public."User"(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- TOC entry 4013 (class 2606 OID 25243)
-- Name: Refund Refund_orderId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."Refund"
    ADD CONSTRAINT "Refund_orderId_fkey" FOREIGN KEY ("orderId") REFERENCES public."Order"(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4014 (class 2606 OID 25233)
-- Name: Refund Refund_organizationId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."Refund"
    ADD CONSTRAINT "Refund_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES public."Organization"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4015 (class 2606 OID 25248)
-- Name: Refund Refund_registerShiftId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."Refund"
    ADD CONSTRAINT "Refund_registerShiftId_fkey" FOREIGN KEY ("registerShiftId") REFERENCES public."RegisterShift"(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4016 (class 2606 OID 25238)
-- Name: Refund Refund_storeId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."Refund"
    ADD CONSTRAINT "Refund_storeId_fkey" FOREIGN KEY ("organizationId", "storeId") REFERENCES public."Store"("organizationId", id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4007 (class 2606 OID 25178)
-- Name: RegisterShift RegisterShift_closedById_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."RegisterShift"
    ADD CONSTRAINT "RegisterShift_closedById_fkey" FOREIGN KEY ("closedById") REFERENCES public."User"(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4008 (class 2606 OID 25173)
-- Name: RegisterShift RegisterShift_openedById_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."RegisterShift"
    ADD CONSTRAINT "RegisterShift_openedById_fkey" FOREIGN KEY ("openedById") REFERENCES public."User"(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4009 (class 2606 OID 25163)
-- Name: RegisterShift RegisterShift_organizationId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."RegisterShift"
    ADD CONSTRAINT "RegisterShift_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES public."Organization"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4010 (class 2606 OID 25490)
-- Name: RegisterShift RegisterShift_organizationId_storeId_registerId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."RegisterShift"
    ADD CONSTRAINT "RegisterShift_organizationId_storeId_registerId_fkey" FOREIGN KEY ("organizationId", "storeId", "registerId") REFERENCES public."PosRegister"("organizationId", "storeId", id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4011 (class 2606 OID 25168)
-- Name: RegisterShift RegisterShift_storeId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."RegisterShift"
    ADD CONSTRAINT "RegisterShift_storeId_fkey" FOREIGN KEY ("organizationId", "storeId") REFERENCES public."Store"("organizationId", id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4022 (class 2606 OID 25288)
-- Name: SaleReturnItem SaleReturnItem_orderItemId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."SaleReturnItem"
    ADD CONSTRAINT "SaleReturnItem_orderItemId_fkey" FOREIGN KEY ("orderItemId") REFERENCES public."OrderItem"(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4023 (class 2606 OID 25283)
-- Name: SaleReturnItem SaleReturnItem_saleReturnId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."SaleReturnItem"
    ADD CONSTRAINT "SaleReturnItem_saleReturnId_fkey" FOREIGN KEY ("saleReturnId") REFERENCES public."SaleReturn"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4017 (class 2606 OID 25278)
-- Name: SaleReturn SaleReturn_createdById_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."SaleReturn"
    ADD CONSTRAINT "SaleReturn_createdById_fkey" FOREIGN KEY ("createdById") REFERENCES public."User"(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- TOC entry 4018 (class 2606 OID 25268)
-- Name: SaleReturn SaleReturn_orderId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."SaleReturn"
    ADD CONSTRAINT "SaleReturn_orderId_fkey" FOREIGN KEY ("orderId") REFERENCES public."Order"(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4019 (class 2606 OID 25258)
-- Name: SaleReturn SaleReturn_organizationId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."SaleReturn"
    ADD CONSTRAINT "SaleReturn_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES public."Organization"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4020 (class 2606 OID 25273)
-- Name: SaleReturn SaleReturn_refundId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."SaleReturn"
    ADD CONSTRAINT "SaleReturn_refundId_fkey" FOREIGN KEY ("refundId") REFERENCES public."Refund"(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4021 (class 2606 OID 25263)
-- Name: SaleReturn SaleReturn_storeId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."SaleReturn"
    ADD CONSTRAINT "SaleReturn_storeId_fkey" FOREIGN KEY ("organizationId", "storeId") REFERENCES public."Store"("organizationId", id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 3989 (class 2606 OID 24962)
-- Name: Session Session_userId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."Session"
    ADD CONSTRAINT "Session_userId_fkey" FOREIGN KEY ("userId") REFERENCES public."User"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 3996 (class 2606 OID 25089)
-- Name: StockTransfer StockTransfer_createdById_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."StockTransfer"
    ADD CONSTRAINT "StockTransfer_createdById_fkey" FOREIGN KEY ("createdById") REFERENCES public."User"(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- TOC entry 3997 (class 2606 OID 25074)
-- Name: StockTransfer StockTransfer_fromStoreId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."StockTransfer"
    ADD CONSTRAINT "StockTransfer_fromStoreId_fkey" FOREIGN KEY ("fromStoreId") REFERENCES public."Store"(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 3998 (class 2606 OID 25069)
-- Name: StockTransfer StockTransfer_organizationId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."StockTransfer"
    ADD CONSTRAINT "StockTransfer_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES public."Organization"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 3999 (class 2606 OID 25079)
-- Name: StockTransfer StockTransfer_toStoreId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."StockTransfer"
    ADD CONSTRAINT "StockTransfer_toStoreId_fkey" FOREIGN KEY ("toStoreId") REFERENCES public."Store"(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4000 (class 2606 OID 25084)
-- Name: StockTransfer StockTransfer_variantId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."StockTransfer"
    ADD CONSTRAINT "StockTransfer_variantId_fkey" FOREIGN KEY ("variantId") REFERENCES public."ProductVariant"(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 3963 (class 2606 OID 24847)
-- Name: Store Store_organizationId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."Store"
    ADD CONSTRAINT "Store_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES public."Organization"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4075 (class 2606 OID 25967)
-- Name: SubscriptionPayment SubscriptionPayment_activatedById_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."SubscriptionPayment"
    ADD CONSTRAINT "SubscriptionPayment_activatedById_fkey" FOREIGN KEY ("activatedById") REFERENCES public."PlatformAdmin"("userId") ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4076 (class 2606 OID 25924)
-- Name: SubscriptionPayment SubscriptionPayment_organizationId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."SubscriptionPayment"
    ADD CONSTRAINT "SubscriptionPayment_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES public."Organization"(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4077 (class 2606 OID 25929)
-- Name: SubscriptionPayment SubscriptionPayment_packageId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."SubscriptionPayment"
    ADD CONSTRAINT "SubscriptionPayment_packageId_fkey" FOREIGN KEY ("packageId") REFERENCES public."SubscriptionPackage"(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4078 (class 2606 OID 25934)
-- Name: SubscriptionPayment SubscriptionPayment_recordedById_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."SubscriptionPayment"
    ADD CONSTRAINT "SubscriptionPayment_recordedById_fkey" FOREIGN KEY ("recordedById") REFERENCES public."PlatformAdmin"("userId") ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4079 (class 2606 OID 25939)
-- Name: SubscriptionPayment SubscriptionPayment_voidedById_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."SubscriptionPayment"
    ADD CONSTRAINT "SubscriptionPayment_voidedById_fkey" FOREIGN KEY ("voidedById") REFERENCES public."PlatformAdmin"("userId") ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4033 (class 2606 OID 25397)
-- Name: SupplierCreditNote SupplierCreditNote_createdById_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."SupplierCreditNote"
    ADD CONSTRAINT "SupplierCreditNote_createdById_fkey" FOREIGN KEY ("createdById") REFERENCES public."User"(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- TOC entry 4034 (class 2606 OID 25382)
-- Name: SupplierCreditNote SupplierCreditNote_organizationId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."SupplierCreditNote"
    ADD CONSTRAINT "SupplierCreditNote_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES public."Organization"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4035 (class 2606 OID 25387)
-- Name: SupplierCreditNote SupplierCreditNote_storeId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."SupplierCreditNote"
    ADD CONSTRAINT "SupplierCreditNote_storeId_fkey" FOREIGN KEY ("organizationId", "storeId") REFERENCES public."Store"("organizationId", id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4036 (class 2606 OID 25392)
-- Name: SupplierCreditNote SupplierCreditNote_supplierInvoiceId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."SupplierCreditNote"
    ADD CONSTRAINT "SupplierCreditNote_supplierInvoiceId_fkey" FOREIGN KEY ("organizationId", "storeId", "supplierInvoiceId") REFERENCES public."SupplierInvoice"("organizationId", "storeId", id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4062 (class 2606 OID 25734)
-- Name: SupplierFollowUp SupplierFollowUp_createdById_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."SupplierFollowUp"
    ADD CONSTRAINT "SupplierFollowUp_createdById_fkey" FOREIGN KEY ("createdById") REFERENCES public."User"(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- TOC entry 4063 (class 2606 OID 25719)
-- Name: SupplierFollowUp SupplierFollowUp_organizationId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."SupplierFollowUp"
    ADD CONSTRAINT "SupplierFollowUp_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES public."Organization"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4064 (class 2606 OID 25724)
-- Name: SupplierFollowUp SupplierFollowUp_organizationId_storeId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."SupplierFollowUp"
    ADD CONSTRAINT "SupplierFollowUp_organizationId_storeId_fkey" FOREIGN KEY ("organizationId", "storeId") REFERENCES public."Store"("organizationId", id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4065 (class 2606 OID 25729)
-- Name: SupplierFollowUp SupplierFollowUp_organizationId_storeId_purchaseOrderId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."SupplierFollowUp"
    ADD CONSTRAINT "SupplierFollowUp_organizationId_storeId_purchaseOrderId_fkey" FOREIGN KEY ("organizationId", "storeId", "purchaseOrderId") REFERENCES public."PurchaseOrder"("organizationId", "storeId", id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4029 (class 2606 OID 25377)
-- Name: SupplierInvoicePayment SupplierInvoicePayment_createdById_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."SupplierInvoicePayment"
    ADD CONSTRAINT "SupplierInvoicePayment_createdById_fkey" FOREIGN KEY ("createdById") REFERENCES public."User"(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- TOC entry 4030 (class 2606 OID 25362)
-- Name: SupplierInvoicePayment SupplierInvoicePayment_organizationId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."SupplierInvoicePayment"
    ADD CONSTRAINT "SupplierInvoicePayment_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES public."Organization"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4031 (class 2606 OID 25367)
-- Name: SupplierInvoicePayment SupplierInvoicePayment_storeId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."SupplierInvoicePayment"
    ADD CONSTRAINT "SupplierInvoicePayment_storeId_fkey" FOREIGN KEY ("organizationId", "storeId") REFERENCES public."Store"("organizationId", id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4032 (class 2606 OID 25372)
-- Name: SupplierInvoicePayment SupplierInvoicePayment_supplierInvoiceId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."SupplierInvoicePayment"
    ADD CONSTRAINT "SupplierInvoicePayment_supplierInvoiceId_fkey" FOREIGN KEY ("organizationId", "storeId", "supplierInvoiceId") REFERENCES public."SupplierInvoice"("organizationId", "storeId", id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4024 (class 2606 OID 25357)
-- Name: SupplierInvoice SupplierInvoice_createdById_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."SupplierInvoice"
    ADD CONSTRAINT "SupplierInvoice_createdById_fkey" FOREIGN KEY ("createdById") REFERENCES public."User"(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- TOC entry 4025 (class 2606 OID 25337)
-- Name: SupplierInvoice SupplierInvoice_organizationId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."SupplierInvoice"
    ADD CONSTRAINT "SupplierInvoice_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES public."Organization"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4026 (class 2606 OID 25352)
-- Name: SupplierInvoice SupplierInvoice_purchaseOrderId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."SupplierInvoice"
    ADD CONSTRAINT "SupplierInvoice_purchaseOrderId_fkey" FOREIGN KEY ("organizationId", "storeId", "purchaseOrderId") REFERENCES public."PurchaseOrder"("organizationId", "storeId", id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4027 (class 2606 OID 25342)
-- Name: SupplierInvoice SupplierInvoice_storeId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."SupplierInvoice"
    ADD CONSTRAINT "SupplierInvoice_storeId_fkey" FOREIGN KEY ("organizationId", "storeId") REFERENCES public."Store"("organizationId", id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4028 (class 2606 OID 25347)
-- Name: SupplierInvoice SupplierInvoice_supplierId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."SupplierInvoice"
    ADD CONSTRAINT "SupplierInvoice_supplierId_fkey" FOREIGN KEY ("organizationId", "supplierId") REFERENCES public."Supplier"("organizationId", id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4005 (class 2606 OID 25143)
-- Name: SupplierReturnItem SupplierReturnItem_purchaseOrderItemId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."SupplierReturnItem"
    ADD CONSTRAINT "SupplierReturnItem_purchaseOrderItemId_fkey" FOREIGN KEY ("purchaseOrderItemId") REFERENCES public."PurchaseOrderItem"(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4006 (class 2606 OID 25138)
-- Name: SupplierReturnItem SupplierReturnItem_supplierReturnId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."SupplierReturnItem"
    ADD CONSTRAINT "SupplierReturnItem_supplierReturnId_fkey" FOREIGN KEY ("supplierReturnId") REFERENCES public."SupplierReturn"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4001 (class 2606 OID 25133)
-- Name: SupplierReturn SupplierReturn_createdById_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."SupplierReturn"
    ADD CONSTRAINT "SupplierReturn_createdById_fkey" FOREIGN KEY ("createdById") REFERENCES public."User"(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- TOC entry 4002 (class 2606 OID 25118)
-- Name: SupplierReturn SupplierReturn_organizationId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."SupplierReturn"
    ADD CONSTRAINT "SupplierReturn_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES public."Organization"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4003 (class 2606 OID 25128)
-- Name: SupplierReturn SupplierReturn_purchaseOrderId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."SupplierReturn"
    ADD CONSTRAINT "SupplierReturn_purchaseOrderId_fkey" FOREIGN KEY ("organizationId", "purchaseOrderId") REFERENCES public."PurchaseOrder"("organizationId", id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 4004 (class 2606 OID 25123)
-- Name: SupplierReturn SupplierReturn_storeId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."SupplierReturn"
    ADD CONSTRAINT "SupplierReturn_storeId_fkey" FOREIGN KEY ("organizationId", "storeId") REFERENCES public."Store"("organizationId", id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 3990 (class 2606 OID 24992)
-- Name: Supplier Supplier_organizationId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."Supplier"
    ADD CONSTRAINT "Supplier_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES public."Organization"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4070 (class 2606 OID 25840)
-- Name: TaxRateSetting TaxRateSetting_organizationId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: saleserp_app
--

ALTER TABLE ONLY public."TaxRateSetting"
    ADD CONSTRAINT "TaxRateSetting_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES public."Organization"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4284 (class 0 OID 0)
-- Dependencies: 6
-- Name: SCHEMA public; Type: ACL; Schema: -; Owner: pg_database_owner
--

GRANT ALL ON SCHEMA public TO saleserp_app;


-- Completed on 2026-12-19 14:44:45 UTC

--
-- PostgreSQL database dump complete
--

\unrestrict xfazQRuhAyYwsJSX3knpz7IwqXMvV88js3ETBEMenbR2hQ1ysd12eUBbPUt4AJJ

