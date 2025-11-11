// Theme Switcher - centralized
document.addEventListener('DOMContentLoaded', function() {
    const themeToggle = document.getElementById('themeToggle');
    const body = document.body;

    if (themeToggle) {
        const icon = themeToggle.querySelector('i');

        // Load saved theme or default to light
        const savedTheme = localStorage.getItem('theme');
        if (savedTheme === 'dark-theme') {
            body.classList.add('dark-theme');
            if (icon) {
                icon.classList.remove('fa-moon');
                icon.classList.add('fa-sun');
            }
        }

        // Theme toggle event
        themeToggle.addEventListener('click', function() {
            body.classList.toggle('dark-theme');
            const isDark = body.classList.contains('dark-theme');

            // Update icon
            if (icon) {
                if (isDark) {
                    icon.classList.remove('fa-moon');
                    icon.classList.add('fa-sun');
                } else {
                    icon.classList.remove('fa-sun');
                    icon.classList.add('fa-moon');
                }
            }

            // Save preference
            localStorage.setItem('theme', isDark ? 'dark-theme' : 'light-theme');
        });
    } else {
        // If no toggle on page, still apply saved theme
        const savedTheme = localStorage.getItem('theme');
        if (savedTheme === 'dark-theme') {
            body.classList.add('dark-theme');
        }
    }
});
