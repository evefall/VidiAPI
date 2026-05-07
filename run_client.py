"""Entry point for the ViDi Client Control Panel."""

import os
import uvicorn

if __name__ == "__main__":
    uvicorn.run(
        "vidi_client:app",
        host=os.getenv("VIDI_CLIENT_BIND_HOST", "0.0.0.0"),
        port=int(os.getenv("VIDI_CLIENT_BIND_PORT", "8080")),
        reload=False,
    )
