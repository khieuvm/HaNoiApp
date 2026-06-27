-- AlterTable
ALTER TABLE "directory_items" ADD COLUMN     "addressVi" TEXT;

-- AlterTable
ALTER TABLE "events" ADD COLUMN     "addressVi" TEXT,
ADD COLUMN     "locationVi" TEXT;
