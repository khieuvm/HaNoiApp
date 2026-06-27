import { PrismaClient, ContentStatus } from '@prisma/client';
import { parentCategories, subCategories, standaloneCats } from './seed-data/categories';
import { events } from './seed-data/events';
import { offers } from './seed-data/offers';
import { directoryItems } from './seed-data/directory-items';

const prisma = new PrismaClient();

async function main() {
  // ── Clean existing data (idempotent seed) ──
  await prisma.directoryItem.deleteMany({});
  await prisma.event.deleteMany({});
  await prisma.offer.deleteMany({});

  // ── Parent categories ──
  const parents = await Promise.all(
    parentCategories.map((c) =>
      prisma.category.upsert({
        where: { slug: c.slug },
        update: { name: c.name, nameVi: c.nameVi, icon: c.icon },
        create: c,
      }),
    ),
  );
  const parentMap = Object.fromEntries(parents.map((p) => [p.slug, p.id]));

  // ── Subcategories ──
  await Promise.all(
    subCategories.map((s) =>
      prisma.category.upsert({
        where: { slug: s.slug },
        update: { name: s.name, nameVi: s.nameVi, icon: s.icon, parentId: parentMap[s.parentSlug] },
        create: { name: s.name, nameVi: s.nameVi, slug: s.slug, icon: s.icon, parentId: parentMap[s.parentSlug] },
      }),
    ),
  );

  // ── Standalone categories (for events/offers) ──
  await Promise.all(
    standaloneCats.map((c) =>
      prisma.category.upsert({
        where: { slug: c.slug },
        update: { name: c.name, nameVi: c.nameVi, icon: c.icon },
        create: c,
      }),
    ),
  );

  // ── Build slug → id map for all categories ──
  const allCats = await prisma.category.findMany();
  const catBySlug = Object.fromEntries(allCats.map((c) => [c.slug, c.id]));

  // ── Seed events ──
  for (const e of events) {
    const { categorySlug, descriptionVi, ...rest } = e;
    await prisma.event.create({
      data: {
        ...rest,
        descriptionVi,
        categoryId: catBySlug[categorySlug] ?? null,
      },
    });
  }

  // ── Seed offers ──
  for (const o of offers) {
    const { categorySlug, descriptionVi, ...rest } = o;
    await prisma.offer.create({
      data: {
        ...rest,
        descriptionVi,
        categoryId: categorySlug ? catBySlug[categorySlug] ?? null : null,
      },
    });
  }

  // ── Seed directory items ──
  for (const d of directoryItems) {
    const { categorySlug, descriptionVi, ...rest } = d;
    await prisma.directoryItem.create({
      data: {
        ...rest,
        descriptionVi,
        categoryId: catBySlug[categorySlug],
      },
    });
  }

  console.log(
    `Seeded ${parentCategories.length} parent categories + ${subCategories.length} subcategories, ` +
      `${events.length} events, ${offers.length} offers, ${directoryItems.length} directory items`,
  );
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
