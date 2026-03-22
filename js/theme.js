(function (global) {
    'use strict';

    var THEME_KEY = 'theme';

    function initTheme() {
        var savedTheme = localStorage.getItem(THEME_KEY) || 'light';
        document.documentElement.setAttribute('data-bs-theme', savedTheme);
        return savedTheme === 'dark';
    }

    function themeToggle() {
        return {
            isDarkMode: document.documentElement.getAttribute('data-bs-theme') === 'dark',

            toggleTheme: function () {
                var currentTheme = document.documentElement.getAttribute('data-bs-theme');
                var newTheme = currentTheme === 'dark' ? 'light' : 'dark';
                document.documentElement.setAttribute('data-bs-theme', newTheme);
                localStorage.setItem(THEME_KEY, newTheme);
                this.isDarkMode = newTheme === 'dark';
            }
        };
    }

    initTheme();

    global.themeToggle = themeToggle;
})(typeof window !== 'undefined' ? window : globalThis);
