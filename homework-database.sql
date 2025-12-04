
-- SECTION 1: Búa til grunntöflur


CREATE TABLE artists (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    year_born INTEGER
);

CREATE TABLE genres (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE albums (
    id SERIAL PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    release_year INTEGER,
    artist_id INTEGER
);

CREATE TABLE songs (
    id SERIAL PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    duration_seconds INTEGER,
    album_id INTEGER
);


-- SECTION 2: Æfa alter table aðgerðir


ALTER TABLE artists
ADD COLUMN active BOOLEAN DEFAULT TRUE;

ALTER TABLE artists
ALTER COLUMN year_born TYPE SMALLINT;

ALTER TABLE artists
ADD CONSTRAINT check_year_born_range
CHECK (year_born >= 1900 AND year_born <= 2030);

ALTER TABLE genres
ADD COLUMN description TEXT DEFAULT 'No discription';

-- SECTION 3:  Skrifa einfaldar fyrirspurnir á eina töflu

INSERT INTO artists (name, year_born, active)
VALUES ('Taylor Swift', 1989, TRUE);

INSERT INTO artists (name, year_born, active)
VALUES 
('Ed Sheeran', 1991, TRUE),
('Adele', 1988, TRUE),
('The Beatles', 1960, FALSE),
('Beyoncé', 1981, TRUE);

INSERT INTO genres (name, description)
VALUES
('Pop', 'Popular contemporary music'),
('Rock', 'Rock music and related styles'),
('Hip-Hop', 'Rap, hip-hop, urban music'),
('Electronic', 'Electronic and dance music'),
('Folk', 'Traditional or acoustic singer-songwriter music');

INSERT INTO albums (title, release_year, artist_id)
VALUES
('1989', 2014, 1),
('Divide', 2017, 2),
('25', 2015, 3),
('Abbey Road', 1969, 4),
('Lemonade', 2016, 5);

INSERT INTO songs (title, duration_seconds, album_id)
VALUES
('Blank Space', 231, 1),
('Style', 231, 1),
('Shake It Off', 242, 1),

('Shape of You', 233, 2),
('Castle on the Hill', 261, 2),

('Hello', 295, 3),
('Send My Love', 223, 3),

('Come Together', 259, 4),
('Something', 182, 4),

('Formation', 213, 5),
('Hold Up', 225, 5);

-- Section 4: Búa til tengitöflur fyrir foreign keys

CREATE TABLE artist_genres (
    artist_id INTEGER REFERENCES artists(id) ON DELETE CASCADE,
    genre_id INTEGER REFERENCES genres(id) ON DELETE CASCADE,
    PRIMARY KEY (artist_id, genre_id)
);

INSERT INTO artist_genres (artist_id, genre_id)
VALUES
(1, 1),
(1, 5),
(2, 1),
(2, 5),
(3, 1),
(4, 2),
(4, 5),
(5, 1),
(5, 3);


-- Section 5: ÆFa einfaldar Join aðgerðir 

SELECT 
    albums.title AS album,
    albums.release_year,
    artists.name AS artist
FROM albums
JOIN artists ON albums.artist_id = artists.id;

SELECT 
    songs.title AS song,
    songs.duration_seconds AS duration,
    albums.title AS album
FROM songs
JOIN albums ON songs.album_id = albums.id;

SELECT
    artists.name AS artist,
    genres.name AS genre
FROM artists
JOIN artist_genres ON artists.id = artist_genres.artist_id
JOIN genres ON artist_genres.genre_id = genres.id
ORDER BY artist, genre;

SELECT
    artists.name AS artist,
    albums.title AS album,
    genres.name AS genre
FROM artists
JOIN albums ON albums.artist_id = artists.id
JOIN artist_genres ON artists.id = artist_genres.artist_id
JOIN genres ON genres.id = artist_genres.genre_id
ORDER BY artist, album, genre;

SELECT 
    artists.name AS artist,
    albums.title AS album,
    songs.title AS song
FROM artists
JOIN albums ON albums.artist_id = artists.id
JOIN songs ON songs.album_id = albums.id
WHERE artists.name = 'Taylor Swift'
ORDER BY album, song;

SELECT
    songs.title AS song,
    artists.name AS artist,
    genres.name AS genre
FROM songs
JOIN albums ON songs.album_id = albums.id
JOIN artists ON albums.artist_id = artists.id
JOIN artist_genres ON artists.id = artist_genres.artist_id
JOIN genres ON artist_genres.genre_id = genres.id
ORDER BY song, genre;

SELECT
    genres.name AS genre,
    artists.name AS artist,
    albums.title AS album
FROM genres
JOIN artist_genres ON genres.id = artist_genres.genre_id
JOIN artists ON artist_genres.artist_id = artists.id
JOIN albums ON albums.artist_id = artists.id
WHERE LOWER(genres.name) = LOWER('Pop')
ORDER BY artist, album;

-- Section 6 Staðfesta inn hlaðin gögn

SELECT COUNT(*) AS total_artists FROM artists;
SELECT COUNT(*) AS total_albums FROM albums;
SELECT COUNT(*) AS total_songs FROM songs;
SELECT COUNT(*) AS total_genres FROM genres;
SELECT COUNT(*) AS total_genre_links FROM artist_genres;


-- Section 7 Join yfir margar töflur

SELECT
    artists.name AS artist,
    albums.title AS album,
    genres.name AS genre
FROM artists
JOIN albums ON albums.artist_id = artists.id
JOIN artist_genres ON artists.id = artist_genres.artist_id
JOIN genres ON genres.id = artist_genres.genre_id
ORDER BY artist, album, genre;

SELECT
    songs.title AS song,
    songs.duration_seconds AS duration,
    artists.name AS artist,
    albums.title AS album,
    genres.name AS genre
FROM songs
JOIN albums ON songs.album_id = albums.id
JOIN artists ON albums.artist_id = artists.id
JOIN artist_genres ON artists.id = artist_genres.artist_id
JOIN genres ON genres.id = artist_genres.genre_id
ORDER BY artist, album, song, genre;


SELECT
    songs.title,
    songs.duration_seconds,
    artists.name AS artist,
    albums.title AS album
FROM songs
JOIN albums ON songs.album_id = albums.id
JOIN artists ON albums.artist_id = artists.id
WHERE songs.duration_seconds > 240
ORDER BY duration_seconds DESC;

SELECT
    songs.title AS song,
    artists.name AS artist,
    albums.title AS album
FROM songs
JOIN albums ON songs.album_id = albums.id
JOIN artists ON albums.artist_id = artists.id
JOIN artist_genres ON artists.id = artist_genres.artist_id
JOIN genres ON genres.id = artist_genres.genre_id
WHERE genres.name = 'Pop'
ORDER BY artist, album, song;

SELECT
    artists.name AS artist,
    COUNT(albums.id) AS album_count
FROM artists
JOIN artist_genres ON artists.id = artist_genres.artist_id
JOIN genres ON artist_genres.genre_id = genres.id
JOIN albums ON albums.artist_id = artists.id
WHERE genres.name = 'Pop'
GROUP BY artists.name
HAVING COUNT(albums.id) > 1;

-- Section 8 Samantektir með join


SELECT
    albums.title AS album,
    COUNT(songs.id) AS song_count
FROM albums
LEFT JOIN songs ON songs.album_id = albums.id
GROUP BY albums.title
ORDER BY song_count DESC;

SELECT
    ROUND(AVG(duration_seconds), 1) AS avg_duration
FROM songs;

SELECT
    artists.name AS artist,
    MAX(songs.duration_seconds) AS longest,
    MIN(songs.duration_seconds) AS shortest
FROM artists
JOIN albums ON albums.artist_id = artists.id
JOIN songs ON songs.album_id = albums.id
GROUP BY artists.name
ORDER BY artist;


SELECT
    genres.name AS genre,
    COUNT(albums.id) AS album_count
FROM genres
JOIN artist_genres ON genres.id = artist_genres.genre_id
JOIN artists ON artist_genres.artist_id = artists.id
JOIN albums ON albums.artist_id = artists.id
GROUP BY genres.name
ORDER BY album_count DESC;

SELECT
    artists.name AS artist,
    COUNT(songs.id) AS total_songs
FROM artists
JOIN albums ON albums.artist_id = artists.id
JOIN songs ON songs.album_id = albums.id
GROUP BY artists.name
HAVING COUNT(songs.id) > 2;

-- Section 9: Flóknar fyrirspurninr

SELECT
    artists.name AS artist,
    COUNT(songs.id) AS song_count
FROM artists
JOIN albums ON albums.artist_id = artists.id
JOIN songs ON songs.album_id = albums.id
GROUP BY artists.name
ORDER BY song_count DESC;

SELECT
    albums.title AS album,
    SUM(songs.duration_seconds) AS total_duration_seconds
FROM albums
JOIN songs ON songs.album_id = albums.id
GROUP BY albums.title
ORDER BY total_duration_seconds DESC;

SELECT
    genres.name AS genre,
    ROUND(AVG(songs.duration_seconds), 2) AS avg_song_length
FROM genres
JOIN artist_genres ON artist_genres.genre_id = genres.id
JOIN artists ON artists.id = artist_genres.artist_id
JOIN albums ON albums.artist_id = artists.id
JOIN songs ON songs.album_id = albums.id
GROUP BY genres.name
ORDER BY avg_song_length DESC;

SELECT
    artists.name AS artist,
    COUNT(songs.id) AS song_count
FROM artists
JOIN albums ON albums.artist_id = artists.id
JOIN songs ON songs.album_id = albums.id
GROUP BY artists.name
HAVING COUNT(songs.id) > 3
ORDER BY song_count DESC;


-- Section 10: API Sviðsmyndir

SELECT
    songs.title AS song,
    songs.duration_seconds,
    albums.title AS album,
    artists.name AS artist
FROM artists
JOIN albums ON albums.artist_id = artists.id
JOIN songs ON songs.album_id = albums.id
WHERE artists.name = 'Taylor Swift'
ORDER BY album, song;

SELECT
    albums.title AS album,
    artists.name AS artist,
    COUNT(songs.id) AS song_count
FROM albums
LEFT JOIN songs ON songs.album_id = albums.id
JOIN artists ON artists.id = albums.artist_id
GROUP BY albums.id, artists.name
ORDER BY artist, album;


SELECT
    songs.title AS song,
    artists.name AS artist,
    albums.title AS album
FROM songs
JOIN albums ON albums.id = songs.album_id
JOIN artists ON artists.id = albums.artist_id
WHERE songs.title ILIKE '%love%'
ORDER BY song;


SELECT
    genres.name AS genre,
    artists.name AS artist,
    albums.title AS album
FROM genres
JOIN artist_genres ON artist_genres.genre_id = genres.id
JOIN artists ON artists.id = artist_genres.artist_id
JOIN albums ON albums.artist_id = artists.id
ORDER BY genre, artist, album;
