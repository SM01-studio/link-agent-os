// Link Agent Framework E plugin — session.idle 时触发沉淀检查
module.exports = async function(ctx) {
    const { execSync } = require('child_process');
    const path = require('path');
    const os = require('os');
    const linkDir = path.join(os.homedir(), 'link');
    const hookScript = path.join(linkDir, 'scripts', 'link-hook-stop.sh');
    try { execSync(`test -f "${hookScript}"`, { stdio: 'ignore' }); } catch (e) { return; }
    try { execSync(` /bin/bash "${hookScript}" &`, { stdio: 'ignore', detached: true }); } catch (e) {}
};
