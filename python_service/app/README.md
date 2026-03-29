# app/

The service code will be organized into:

- `api/`: FastAPI routers and endpoint composition
- `core/`: configuration, logging, and exception types
- `schemas/`: strictly typed request and response models
- `services/`: orchestration services
- `domain/`: domain models and pure transformers
- `ml/`: MLX model loading, pipeline steps, prompts, and post-processing
- `utils/`: small reusable helpers that do not belong in domain logic
