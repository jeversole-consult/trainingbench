"""
TrainingBench - Version Information

Semantic versioning: MAJOR.MINOR.PATCH
- MAJOR: Breaking changes
- MINOR: New features (backward compatible)
- PATCH: Bug fixes

Pre-launch scheme (current):
- Baseline: 0.0.0 — reset here on 2026-12-11 after pre-launch
  testing cycle (TB-US-109..121) exposed that the prior 1.0.0
  value was aspirational, not accurate.
- Each committed change bumps PATCH (0.0.1, 0.0.2, ...) until
  we close enough for a feature-grade MINOR bump (0.1.0, ...).
- Public launch: 1.0.0.
- No retrofit of past commits — history stands, version marker
  starts fresh here.
"""

__version__ = "0.0.1"
__version_info__ = (0, 0, 1)
__build_date__ = "2026-12-13"
__description__ = "Pre-launch baseline for the TB-US-109..121 test cycle."

# TB-US-123: single source of truth for the project copyright
# notice. UI footers pull this via /version so there's one string
# to update when the year or holder changes.
__copyright__ = "Copyright 2026 Eversole Learning, LLC. All rights reserved."

# Feature set at this version
FEATURES = {
    "multi_database_support": True,
    "database_duplication": True,
    "comparison_tool": True,
    "voice_interface": True,
    "document_processing": {
        "pdf": True,
        "docx": True,
        "xlsx": True,
        "images_ocr": True,
        "text": True
    },
    "gpu_acceleration": True,
    "web_authentication": True,
    "session_tracking": True,
    "query_logging": True,
    "folder_organization": True,
    "ml_training_platform": {
        "master_query_log": True,
        "training_set_manager": True,
        "training_run_tracker": True,
        "experiment_tracking": True,
        "real_time_progress": True,
        "checkpoint_management": True,
        "run_comparison": True,
        "automatic_logging": True,
        "training_set_viewer": True,
        "session_to_set_completion": True
    }
}

# Technical stack
TECH_STACK = {
    "backend": "FastAPI",
    "vector_db": "ChromaDB",
    "embeddings": "sentence-transformers (all-MiniLM-L6-v2)",
    "llm": "Ollama (llama3.1:8b)",
    "frontend": "Vanilla JavaScript",
    "gpu": "CUDA (NVIDIA RTX 3090)"
}

def get_version():
    """Return version string."""
    return __version__

def get_version_info():
    """Return detailed version information."""
    return {
        "version": __version__,
        "build_date": __build_date__,
        "description": __description__,
        "copyright": __copyright__,
        "features": FEATURES,
        "tech_stack": TECH_STACK
    }
