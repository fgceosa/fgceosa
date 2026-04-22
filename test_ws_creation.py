from app.core.db import engine
from app.models import User, WorkspaceCreate
from app.services import workspace_service
from sqlmodel import Session, select
import uuid

with Session(engine) as session:
    user = session.exec(select(User).where(User.email == "hello@devscourtai.com")).first()
    if not user:
        print("User not found")
        exit()
        
    ws_in = WorkspaceCreate(name="Test Workspace 2", description="Testing creation 2")
    try:
        ws = workspace_service.create_workspace(session=session, workspace_in=ws_in, user=user)
        print(f"Workspace created: {ws.name} (ID: {ws.id})")
        
        # Verify access
        from app.models import Workspace as WorkspaceModel
        db_ws = session.get(WorkspaceModel, ws.id)
        workspace_service.check_workspace_access(session=session, workspace=db_ws, user=user)
        print("Check workspace access: SUCCESS")
    except Exception as e:
        print(f"Error type: {type(e)}")
        print(f"Error: {e}")
        import traceback
        traceback.print_exc()
