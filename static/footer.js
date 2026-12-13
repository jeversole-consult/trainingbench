// TB-US-123: populate footer copyright from /version. One string in
// backend/version.py drives every footer in the UI.
//
// Usage: add `class="tb-footer-copyright"` to any element. On page
// load this script fetches /version and sets the element's textContent
// to version_info.copyright. Multiple elements per page are supported.
//
// Loaded on gate.html, login.html, index.html, training_sets.html
// (all pages that display the footer).

(function () {
    async function populate() {
        const targets = document.querySelectorAll('.tb-footer-copyright');
        if (!targets.length) return;
        try {
            const res = await fetch('/version', { cache: 'no-store' });
            if (!res.ok) return;
            const info = await res.json();
            if (!info || !info.copyright) return;
            targets.forEach(el => { el.textContent = info.copyright; });
        } catch (e) {
            // Fail quietly — footer stays empty rather than leaking
            // a stale hardcoded string.
        }
    }

    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', populate);
    } else {
        populate();
    }
})();
