import Image from "next/image";

type ReceiptProfile = {
  address: string | null;
  phone: string | null;
  email: string | null;
  taxId: string | null;
  logo: Uint8Array | null;
  logoType: string | null;
};

export function ReceiptCompanyInfo({ name, profile }: { name: string; profile: ReceiptProfile | null }) {
  if (profile?.logo && profile.logoType !== "image/png" && profile.logoType !== "image/jpeg") {
    throw new Error("Company logo has an unsupported image type.");
  }
  const logo = profile?.logo && profile.logoType
    ? `data:${profile.logoType};base64,${Buffer.from(profile.logo).toString("base64")}`
    : null;
  return (
    <>
      {logo && <Image className="receipt-company-logo" src={logo} alt={`${name} logo`} width={160} height={80} unoptimized />}
      <h2>{name}</h2>
      {profile?.address && <p>{profile.address}</p>}
      {profile?.phone && <p>{profile.phone}</p>}
      {profile?.email && <p>{profile.email}</p>}
      {profile?.taxId && <p>Tax ID: {profile.taxId}</p>}
    </>
  );
}
