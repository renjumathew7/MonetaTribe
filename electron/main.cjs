const { app, BrowserWindow, shell } = require("electron");
const path = require("node:path");
const { pathToFileURL } = require("node:url");

const appDirectory = path.resolve(__dirname, "..");
const appEntry = path.join(appDirectory, "index.html");
const appOrigin = pathToFileURL(`${appDirectory}${path.sep}`).href;

app.setName("MonetaTribe");

function createWindow() {
    const window = new BrowserWindow({
        width: 1360,
        height: 920,
        minWidth: 360,
        minHeight: 640,
        show: false,
        autoHideMenuBar: true,
        icon: path.join(appDirectory, "pwa-icon-512.png"),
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
        if (url.startsWith(appOrigin)) return;
        event.preventDefault();
        if (url.startsWith("https:") || url.startsWith("mailto:")) shell.openExternal(url);
    });

    window.loadFile(appEntry);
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
