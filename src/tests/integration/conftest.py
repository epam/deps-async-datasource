import os

import pytest_asyncio

from deps_async_datasource.async_datasource import AsyncDatabase


@pytest_asyncio.fixture
async def database():
    db = AsyncDatabase(
        username=os.environ.get("DATABASE_USER"),
        password=os.environ.get("DATABASE_PASSWORD"),
        host=os.environ.get("DATABASE_HOST"),
        port=int(os.environ.get("DATABASE_PORT")),
        database=os.environ.get("DATABASE_DB"),
    )
    await db.connect()

    try:
        yield db

    finally:
        await db.close()


@pytest_asyncio.fixture
async def connection(database):
    conn = await database.acquire_connection()
    transaction = conn.transaction()

    try:
        await transaction.start()
        yield conn

    finally:
        await transaction.rollback()
        await database.release_connection(conn)
