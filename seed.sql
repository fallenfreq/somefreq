-- Somefreq's own seed: its title and menu, and the collections the menu links to, published and empty.
-- What's there already is left as it is: a title or menu changed since on /admin/data, a collection
-- whose address is taken. Somefreq's alone; the platform's seed (sitefreq-seed) doesn't know it.
--   local: pnpm seed:site:local
--   live:  pnpm seed:site:live
INSERT OR IGNORE INTO site_tags (name, slug, published, created_at, updated_at) VALUES
  ('Branding', 'branding', 1, unixepoch(), unixepoch()),
  ('Software Development', 'software-development', 1, unixepoch(), unixepoch());

INSERT OR IGNORE INTO site_data (entry_id, value, version, saved_from) VALUES
  ('siteTitle', '"somefreq"', 1, '00000000-0000-4000-8000-000000000000'),
  ('mainMenu', '[{"title":"Contact","icon":"info","to":"/contact"},{"title":"Portfolio","icon":"dashboard","children":[{"title":"Branding","icon":"view_comfy","to":"/c/branding"},{"title":"Software Development","icon":"view_comfy","to":"/c/software-development"}]},{"title":"Demo","icon":"science","children":[{"title":"Editor","icon":"edit_note","to":"/demo/editor"},{"title":"Map","icon":"map","to":"/demo/map"}]}]', 1, '00000000-0000-4000-8000-000000000000');
