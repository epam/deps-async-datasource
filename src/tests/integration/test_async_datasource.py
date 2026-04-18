import pytest


@pytest.mark.asyncio
async def test_async_datasource__healthcheck(database):
    await database.healthcheck()


@pytest.mark.asyncio
async def test_async_datasource__fetch(connection):
    await connection.execute("insert into test (pk, name) values (10, 'test');")

    res = await connection.fetch("select from test where pk = '10';")

    assert res


@pytest.mark.asyncio
async def test_async_datasource__fetch__no_result(connection):
    res = await connection.fetch("select from test where pk = '10';")

    assert not res
