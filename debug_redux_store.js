// Paste this in your browser console while on http://localhost:3000/admin/audit-log
// This will show you exactly what data is in the Redux store

console.log('=== AUDIT LOG REDUX STATE ===');
const state = window.__REDUX_DEVTOOLS_EXTENSION__?.() || {};

// Try to access the store
if (window.store) {
    const auditLogState = window.store.getState().auditLog;
    console.log('Audit Log State:', JSON.stringify(auditLogState, null, 2));
} else {
    console.log('Store not found on window object');
    console.log('Checking localStorage for persisted state...');

    // Check localStorage
    const persistKey = 'persist:qorebit';
    const persistedState = localStorage.getItem(persistKey);

    if (persistedState) {
        const parsed = JSON.parse(persistedState);
        console.log('Persisted State Keys:', Object.keys(parsed));

        if (parsed.auditLog) {
            console.log('Audit Log from localStorage:', JSON.parse(parsed.auditLog));
        } else {
            console.log('No auditLog in persisted state');
        }
    } else {
        console.log('No persisted state found');
    }
}

console.log('\n=== CHECKING ALL LOCALSTORAGE ===');
for (let i = 0; i < localStorage.length; i++) {
    const key = localStorage.key(i);
    console.log(`${key}:`, localStorage.getItem(key).substring(0, 100) + '...');
}
