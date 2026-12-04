const { app, BrowserWindow, shell } = require("electron");
const path = require("node:path");

const appDirectory = path.resolve(__dirname, "..");
const appUrl = "https://renjumathew7.github.io/MonetaTribe/";
const appAddress = new URL(appUrl);

app.setName("MonetaTribe");

function createWindow() {
    const window = new BrowserWindow({
        width: 1360,
        height: 920,
        minWidth: 360,
        minHeight: 640,
        show: false,
        autoHideMenuBar: true,
        icon: path.join(appDirectory, "monetatribe-family-icon.png"),
        backgroundColor: "#f3f6f3",
        webPreferences: {
            contextIsolation: true,
            nodeIntegration: false,
            sandbox: true
        }
    });

    window.once("ready-to-show", () => window.show());
    window.webContents.setWindowOpenHandler(({ url }) => {
        if (url.startsWith("https:") || url.startsWith("mailto:")) shell.openExternal(url);
        return { action: "deny" };
    });
    window.webContents.on("will-navigate", (event, url) => {
        let destination;
        try { destination = new URL(url); } catch {}
        if (destination?.origin === appAddress.origin && destination.pathname.startsWith(appAddress.pathname)) return;
        event.preventDefault();
        if (url.startsWith("https:") || url.startsWith("mailto:")) shell.openExternal(url);
    });

    window.loadURL(appUrl);
}

app.whenReady().then(() => {
    createWindow();
    app.on("activate", () => {
        if (BrowserWindow.getAllWindows().length === 0) createWindow();
    });
});

app.on("window-all-closed", () => {
    if (process.platform !== "darwin") app.quit();
});
