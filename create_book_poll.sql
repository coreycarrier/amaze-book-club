-- Book poll: members vote on which book to read next.
-- Run this in your Supabase SQL editor (Dashboard → SQL Editor → New query).
--
-- Separate from poll_config / poll_votes (the date poll) so both can be open
-- at once. This loads the books but leaves the poll CLOSED: open it from
-- Organizer → 📖 Book Poll. Safe to re-run; it never touches votes or
-- whether the poll is open.

CREATE TABLE IF NOT EXISTS book_poll_config (
  id            text PRIMARY KEY DEFAULT 'active',
  title         text        NOT NULL DEFAULT 'What should we read next?',
  books         jsonb       NOT NULL DEFAULT '[]'::jsonb,
  ratings_as_of date,
  max_picks     int         NOT NULL DEFAULT 3 CHECK (max_picks >= 1),
  active        boolean     NOT NULL DEFAULT false,
  updated_at    timestamptz NOT NULL DEFAULT now()
);

-- One row per member, so simultaneous votes can't overwrite each other
CREATE TABLE IF NOT EXISTS book_poll_votes (
  voter_email text PRIMARY KEY,              -- always stored lowercase
  voter_name  text        NOT NULL,
  picks       text[]      NOT NULL CHECK (cardinality(picks) >= 1),  -- book ids
  updated_at  timestamptz NOT NULL DEFAULT now()
);

-- Same open access as the site's other voting tables (anon key reads + writes)
ALTER TABLE book_poll_config ENABLE ROW LEVEL SECURITY;
ALTER TABLE book_poll_votes  ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "allow_all_book_poll_config" ON book_poll_config;
CREATE POLICY "allow_all_book_poll_config" ON book_poll_config
  FOR ALL USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "allow_all_book_poll_votes" ON book_poll_votes;
CREATE POLICY "allow_all_book_poll_votes" ON book_poll_votes
  FOR ALL USING (true) WITH CHECK (true);

-- Goodreads scores are a snapshot taken on ratings_as_of; they don't auto-update.
INSERT INTO book_poll_config (id, title, max_picks, ratings_as_of, books) VALUES (
  'active', 'What should we read next?', 3, '2026-12-19',
  $json$[
    {"id":"four-winds","title":"The Four Winds","author":"Kristin Hannah","pages":464,
     "rating":4.30,"ratings":"1.1M","goodreads":"https://www.goodreads.com/book/show/53138081",
     "isbn":"9781250178602","cover":"https://covers.openlibrary.org/b/id/10675593-M.jpg",
     "genre":"Fiction · Historical",
     "blurb":"In 1934 Texas, drought and the Great Depression are destroying Elsa Martinelli's farm. She has to choose between fighting for her land and heading to California for a better life."},
    {"id":"society-of-lies","title":"Society of Lies","author":"Lauren Ling Brown","pages":384,
     "rating":3.52,"ratings":"106K","goodreads":"https://www.goodreads.com/book/show/202102003",
     "isbn":"9780593723357","cover":"https://covers.openlibrary.org/b/id/14821620-M.jpg",
     "genre":"Fiction · Thriller",
     "blurb":"Maya is back at Princeton for her reunion and her little sister's graduation when her sister is found dead. Police call it an accident, but Maya suspects there's more to it."},
    {"id":"mama-love","title":"The Many Lives of Mama Love","author":"Lara Love Hardin","pages":319,
     "rating":4.42,"ratings":"161K","goodreads":"https://www.goodreads.com/book/show/64631561",
     "isbn":"9781982197667","cover":"https://covers.openlibrary.org/b/id/15093141-M.jpg",
     "genre":"Nonfiction · Memoir",
     "blurb":"A suburban soccer mom hides a heroin addiction by stealing her neighbors' credit cards, and ends up with 32 felony convictions. She tells the story of jail and her comeback as a ghostwriter."},
    {"id":"into-the-blue","title":"Into the Blue","author":"Emma Brodie","pages":448,
     "rating":3.95,"ratings":"169K","goodreads":"https://www.goodreads.com/book/show/242765313",
     "isbn":"9798217093700","cover":"https://covers.openlibrary.org/b/id/15265886-M.jpg",
     "genre":"Fiction · Romance",
     "blurb":"AJ and Noah bond as teenagers and acting partners, until he disappears without a word. Seven years later he's a Hollywood heartthrob, and they're cast in the same sci-fi show."},
    {"id":"colors-of-the-dark","title":"All the Colors of the Dark","author":"Chris Whitaker","pages":597,
     "rating":4.22,"ratings":"554K","goodreads":"https://www.goodreads.com/book/show/215153740",
     "isbn":"9780593798881","cover":"https://covers.openlibrary.org/b/id/14643105-M.jpg",
     "genre":"Fiction · Mystery",
     "blurb":"In 1975, girls are disappearing from a small Missouri town, and a local boy named Patch saves one of them. It's part missing-person mystery, part serial-killer thriller and part love story."},
    {"id":"so-old-so-young","title":"So Old, So Young","author":"Grant Ginder","pages":384,
     "rating":3.71,"ratings":"42K","goodreads":"https://www.goodreads.com/book/show/235992675",
     "isbn":"9781668051771","cover":"https://m.media-amazon.com/images/S/compressed.photo.goodreads.com/books/1749394013i/235992675.jpg",
     "genre":"Fiction · Contemporary",
     "blurb":"Six college friends come together at five parties over twenty years, from East Village apartments to suburban barbecues. It's about how friendships stretch and break as everyone grows up."},
    {"id":"trust","title":"Trust","author":"Hernan Diaz","pages":402,
     "rating":3.79,"ratings":"200K","goodreads":"https://www.goodreads.com/book/show/58210933",
     "isbn":"9780593420317","cover":"https://covers.openlibrary.org/b/id/12742248-M.jpg",
     "genre":"Fiction · Historical",
     "blurb":"A Wall Street tycoon and his wife become enormously rich in 1920s New York. Competing versions of their story leave you working out what really happened, and who gets to tell it."},
    {"id":"indifferent-stars","title":"The Indifferent Stars Above","author":"Daniel James Brown","pages":352,
     "rating":4.24,"ratings":"46K","goodreads":"https://www.goodreads.com/book/show/6033525",
     "isbn":"9780061348105","cover":"https://covers.openlibrary.org/b/id/10765861-M.jpg",
     "genre":"Nonfiction · History",
     "blurb":"The true story of the Donner Party, the pioneers trapped by snow on their way to California. It follows Sarah Graves, a 21-year-old who set out with her family in 1846."},
    {"id":"bad-words","title":"Bad Words","author":"Ríoghnach Robinson","pages":400,
     "rating":4.05,"ratings":"41K","goodreads":"https://www.goodreads.com/book/show/241344658",
     "isbn":"9781250431295","cover":"https://covers.openlibrary.org/b/id/15266042-M.jpg",
     "genre":"Fiction · Romance",
     "blurb":"A critic's brutal review sinks Parker's first novel, and her takedown of his second starts a viral feud. While they spar in public, a quieter conversation begins between them."}
  ]$json$::jsonb
)
ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title, max_picks = EXCLUDED.max_picks,
  ratings_as_of = EXCLUDED.ratings_as_of, books = EXCLUDED.books;
