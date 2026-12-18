"""Local service skeleton. No user data or inference routes."""

from fastapi import FastAPI

app = FastAPI(title="Monarch Protocol", docs_url=None, redoc_url=None, openapi_url=None)


@app.get("/healthz")
async def health() -> dict[str, str]:
    return {"status": "ok"}
