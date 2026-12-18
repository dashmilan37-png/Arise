from unittest import IsolatedAsyncioTestCase

from httpx import ASGITransport, AsyncClient

from app.main import app


class HealthTest(IsolatedAsyncioTestCase):
    async def test_liveness(self):
        async with AsyncClient(
            transport=ASGITransport(app=app), base_url="http://test"
        ) as client:
            response = await client.get("/healthz")
            self.assertEqual(response.status_code, 200)
            self.assertEqual(response.json(), {"status": "ok"})
            missing = await client.post("/assess")
            self.assertEqual(missing.status_code, 404)
