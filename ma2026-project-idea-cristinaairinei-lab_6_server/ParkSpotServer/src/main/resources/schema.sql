CREATE TABLE IF NOT EXISTS parkings (
                                        id TEXT PRIMARY KEY,
                                        name TEXT NOT NULL,
                                        address TEXT NOT NULL,
                                        latitude REAL NOT NULL,
                                        longitude REAL NOT NULL,
                                        parking_type TEXT NOT NULL,
                                        start_time TEXT NOT NULL,
                                        end_time TEXT,
                                        notes TEXT
);
