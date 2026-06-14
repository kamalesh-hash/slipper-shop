<?php

function initDatabase(PDO $pdo): void
{
    $pdo->exec('PRAGMA foreign_keys = ON');

    $tableExists = $pdo->query(
        "SELECT name FROM sqlite_master WHERE type = 'table' AND name = 'users'"
    )->fetch();

    if ($tableExists) {
        return;
    }

    $schemaPath = __DIR__ . '/../database/store.sql';
    if (!file_exists($schemaPath)) {
        throw new RuntimeException('Database schema file not found.');
    }

    $sql = file_get_contents($schemaPath);
    $pdo->exec($sql);
}
