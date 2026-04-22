
import asyncio
from sqlmodel import Session, create_engine, select
from app.copilot.models import Copilot, CopilotWorkspace
from app.core.config import settings
import uuid

# Copilot DB Engine
copilot_engine = create_engine(str(settings.COPILOT_DATABASE_URI))

def check_assignments():
    with Session(copilot_engine) as session:
        assignments = session.exec(select(CopilotWorkspace)).all()
        print(f"Total assignments: {len(assignments)}")
        for a in assignments:
            copilot = session.get(Copilot, a.copilot_id)
            copilot_name = copilot.name if copilot else "Unknown"
            print(f"Copilot: {copilot_name} ({a.copilot_id}) -> Workspace: {a.workspace_id}")

if __name__ == "__main__":
    check_assignments()
