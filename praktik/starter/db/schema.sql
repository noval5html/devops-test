-- Skema awal. Perhatikan: menjalankan file ini dua kali akan gagal.
CREATE TABLE hits (
    id serial PRIMARY KEY,
    note text NOT NULL
);

INSERT INTO hits (note) VALUES ('init');
