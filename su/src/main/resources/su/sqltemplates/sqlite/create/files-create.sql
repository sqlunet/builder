CREATE TABLE ${files.table} (
${files.fileid} INT NOT NULL,
${files.filename} VARCHAR(128) NOT NULL,
${files.version} VARCHAR(5) DEFAULT NULL,
${files.date} DATETIME DEFAULT NULL
);
