import { getCollection } from 'astro:content';

export const searches = async () =>
  (await getCollection('searches')).sort((a, b) => a.data.order - b.data.order);
