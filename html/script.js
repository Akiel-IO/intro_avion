
// Handle NUI messages for logo and welcome screen
window.addEventListener('message', function(event) {
    const data = event.data;
    console.log("[DEBUG] Received NUI message:", JSON.stringify(data));

    if (data.type === 'showLogo') {
        // Show logo with black screen
        const logo = document.getElementById('logo-container');
        const serverLogo = document.getElementById('server-logo');
        serverLogo.src = data.logoUrl || 'https://via.placeholder.com/300x300.png?text=Default+Logo';
        console.log("[DEBUG] Setting logo src to:", serverLogo.src);

        // Handle logo load errors
        serverLogo.onerror = () => {
            console.error("[ERROR] Failed to load logo at:", serverLogo.src);
            serverLogo.src = 'https://via.placeholder.com/300x300.png?text=Logo+Failed'; // Fallback image
            console.log("[DEBUG] Switched to fallback logo:", serverLogo.src);
        };
        serverLogo.onload = () => {
            console.log("[DEBUG] Logo loaded successfully:", serverLogo.src);
        };

        document.querySelector('.full-overlay').classList.add('active');
        logo.style.display = 'block';
        logo.classList.add('active');

        // Logo sequence: hold 2s, pop out
        setTimeout(() => {
            logo.classList.remove('active');
            logo.classList.add('pop-out');
            setTimeout(() => {
                logo.style.display = 'none';
                logo.classList.remove('pop-out');
                document.querySelector('.full-overlay').classList.remove('active');
            }, 500); // Pop-out duration
        }, 2500); // 2s hold + 0.5s pop-in
    }

    if (data.type === 'showWelcome') {
        // Show welcome UI with swiping overlays
        document.getElementById('server-name').textContent = data.serverName;
        document.querySelector('.top-overlay').classList.add('active');
        document.querySelector('.bottom-overlay').classList.add('active');
        document.getElementById('welcome-container').style.display = 'block';

        // Hide after 6s with swipe-out
        setTimeout(() => {
            document.getElementById('welcome-container').style.opacity = '0';
            document.querySelector('.top-overlay').classList.remove('active');
            document.querySelector('.top-overlay').classList.add('swipe-out');
            document.querySelector('.bottom-overlay').classList.remove('active');
            document.querySelector('.bottom-overlay').classList.add('swipe-out');
            setTimeout(() => {
                document.getElementById('welcome-container').style.display = 'none';
                document.getElementById('welcome-container').style.opacity = '1';
                document.querySelector('.top-overlay').classList.remove('swipe-out');
                document.querySelector('.bottom-overlay').classList.remove('swipe-out');
                
                // Notify Lua
                fetch(`https://${GetParentResourceName()}/hideWelcome`, {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({})
                }).then(() => console.log("[DEBUG] Sent hideWelcome callback"));
            }, 500); // Swipe-out duration
        }, 6000);
    }

    if (data.type === 'hideAll') {
        document.querySelector('.full-overlay').classList.remove('active');
        document.querySelector('.top-overlay').classList.remove('active', 'swipe-out');
        document.querySelector('.bottom-overlay').classList.remove('active', 'swipe-out');
        document.getElementById('logo-container').style.display = 'none';
        document.getElementById('welcome-container').style.display = 'none';
        document.getElementById('welcome-container').style.opacity = '1';
    }
});

// Initialize UI
document.querySelector('.top-overlay').classList.remove('active', 'swipe-out');
document.querySelector('.bottom-overlay').classList.remove('active', 'swipe-out');
document.querySelector('.full-overlay').classList.remove('active');
document.getElementById('logo-container').style.display = 'none';
document.getElementById('welcome-container').style.display = 'none';
document.getElementById('welcome-container').style.opacity = '1';
