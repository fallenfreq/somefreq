-- Somefreq's own seed: its title and menu, and what the menu links to, published: its collections,
-- empty, the Contact page and its page frame. What's there already is left as it is: a title or menu changed since
-- on /admin/data, a collection or page whose address is taken. Somefreq's alone; the platform's seed
-- (sitefreq-seed) doesn't know it.
--   local: pnpm seed:site:local
--   live:  pnpm seed:site:live
INSERT OR IGNORE INTO site_tags (name, slug, published, created_at, updated_at) VALUES
  ('Branding', 'branding', 1, unixepoch(), unixepoch()),
  ('Software Development', 'software-development', 1, unixepoch(), unixepoch());

INSERT OR IGNORE INTO site_pages (slug, name, published, content_json, created_at, updated_at) VALUES
  ('contact', 'Contact', 1, '{"type":"doc","content":[{"type":"heading","attrs":{"style":null,"class":"","id":null,"level":1},"content":[{"type":"text","text":"Contact"}]},{"type":"paragraph","attrs":{"style":null,"class":"","id":null},"content":[{"type":"text","text":"Mobile: "},{"type":"text","marks":[{"type":"link","attrs":{"href":"tel:+447572377622","target":"_blank","rel":"noopener noreferrer nofollow","class":null,"title":null}}],"text":"07572377622"}]},{"type":"paragraph","attrs":{"style":null,"class":"","id":null},"content":[{"type":"text","text":"Email: "},{"type":"text","marks":[{"type":"link","attrs":{"href":"mailto:michael@somefreq.com","target":"_blank","rel":"noopener noreferrer nofollow","class":null,"title":null}}],"text":"michael@somefreq.com"}]}]}', unixepoch(), unixepoch());

INSERT OR IGNORE INTO site_data (entry_id, value, version, saved_from) VALUES
  ('siteTitle', '"somefreq"', 1, '00000000-0000-4000-8000-000000000000'),
  ('mainMenu', '[{"title":"Contact","icon":"info","to":"/contact"},{"title":"Portfolio","icon":"dashboard","children":[{"title":"Branding","icon":"view_comfy","to":"/c/branding"},{"title":"Software Development","icon":"view_comfy","to":"/c/software-development"}]},{"title":"Demo","icon":"science","children":[{"title":"Editor","icon":"edit_note","to":"/demo/editor"},{"title":"Map","icon":"map","to":"/demo/map"}]}]', 1, '00000000-0000-4000-8000-000000000000');

-- The page frame every page is in unless it chooses another: the Main frame Sitefreq gives each site, with
-- Somefreq's nav (somefreq-nav) and footer (somefreq-footer) in place of Sitefreq's own, by their ids
-- (src/site.ts). Only while it's as Sitefreq made it: one changed since on /admin/frames is left as it is.
UPDATE site_pages SET
  content_json = '{"type":"doc","content":[{"type":"b3e5d1a8-4c70-4f2b-9d6e-8a1c0f7e3b59"},{"type":"7d1f4c0e-52a9-4b3d-8f16-c9a0e7b25d34"},{"type":"5a9c2e74-1d8b-4e36-a0f7-c4b6d93e1f08","attrs":{"class":"sl-bleed"}}]}',
  version = version + 1,
  updated_at = unixepoch()
WHERE slug = 'main-frame' AND version = 1
  AND content_json = '{"type":"doc","content":[{"type":"4b8e6d13-0f7a-4c52-9e31-a6d85c2f7b04"},{"type":"7d1f4c0e-52a9-4b3d-8f16-c9a0e7b25d34"},{"type":"e90c3a7f-6b24-4d18-8a5e-1f3d9b7c0e62","attrs":{"class":"sl-bleed"}}]}';
