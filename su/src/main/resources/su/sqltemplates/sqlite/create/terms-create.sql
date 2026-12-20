CREATE TABLE ${terms.table} (
${terms.termid} INT NOT NULL,
${terms.term} VARCHAR(128) NOT NULL COLLATE BIN,
${terms.wordid} INTEGER NULL DEFAULT NULL
);
