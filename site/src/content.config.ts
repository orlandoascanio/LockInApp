import { defineCollection } from 'astro:content';
import { glob } from 'astro/loaders';
import { z } from 'astro/zod';

// One search, one page. The file name is the address.
const searches = defineCollection({
  loader: glob({ pattern: '*.md', base: './src/content/searches' }),
  schema: z.object({
    title: z.string().max(60),
    h1: z.string(),
    description: z.string().max(160),
    // The first thing on the page: answer the search in two sentences.
    answer: z.string(),
    // How other pages link here.
    link: z.string(),
    order: z.number(),
    // When the facts about other apps were last checked.
    checked: z.coerce.date(),
    demo: z.boolean().default(false),
  }),
});

export const collections = { searches };
