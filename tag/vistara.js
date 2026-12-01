/**
 * Vistara Ads - Official Web Integration Tag (vistara.js)
 * Lightweight, async, privacy-compliant, iframe-sandboxed ad loader with auto-rotation.
 */
(function() {
    'use strict';

    function getBaseUrl() {
        const scripts = document.getElementsByTagName('script');
        for (let i = 0; i < scripts.length; i++) {
            const src = scripts[i].src;
            if (src && src.includes('/tag/vistara.js')) {
                try {
                    const url = new URL(src);
                    return url.origin;
                } catch (_) {}
            }
        }
        // Fallback for local files / default port
        if (window.location.protocol === 'file:' || !window.location.port) {
            return 'http://localhost:8088';
        }
        return window.location.origin;
    }

    const BASE_URL = getBaseUrl();

    function initPlacement(container) {
        if (container.dataset.vistaraLoaded === 'true') return;
        container.dataset.vistaraLoaded = 'true';

        const placementId = container.dataset.vistaraPlacement;
        if (!placementId) return;

        const width = parseInt(container.dataset.width || container.style.width || '300', 10);
        const height = parseInt(container.dataset.height || container.style.height || '250', 10);
        const originDomain = window.location.hostname || 'localhost';
        const publisherToken = container.dataset.vistaraToken || '';
        const durationSec = parseInt(container.dataset.vistaraDuration || container.dataset.vistaraRefresh || '0', 10);

        let endpoint = `${BASE_URL}/serve/v1/ad?placementId=${encodeURIComponent(placementId)}&width=${width}&height=${height}&domain=${encodeURIComponent(originDomain)}`;
        if (publisherToken) {
            endpoint += `&publisherToken=${encodeURIComponent(publisherToken)}`;
        }

        try {
            window.dispatchEvent(new CustomEvent('vistara:request', { detail: { placementId, width, height, publisherToken, duration: durationSec } }));
        } catch (_) {}

        const headers = { 'Accept': 'application/json' };
        if (publisherToken) {
            headers['X-Publisher-Token'] = publisherToken;
        }

        fetch(endpoint, {
            method: 'GET',
            headers: headers,
            mode: 'cors'
        })
        .then(res => {
            if (!res.ok) throw new Error('HTTP ' + res.status);
            return res.json();
        })
        .then(response => {
            if (!response.success || !response.data || response.data.status !== 'FILLED') {
                handleNoFill(container, placementId, width, height);
                return;
            }

            renderAd(container, response.data, width, height);
            try {
                window.dispatchEvent(new CustomEvent('vistara:filled', { detail: { placementId, ad: response.data } }));
            } catch (_) {}

            // Setup auto-rotation if duration is set
            setupAutoRotation(container, endpoint, headers, width, height, placementId, durationSec);
        })
        .catch(err => {
            console.warn('[Vistara Ads] Live ad load issue for placement:', placementId, err);
            handleNoFill(container, placementId, width, height);
            try {
                window.dispatchEvent(new CustomEvent('vistara:error', { detail: { placementId, error: err.message } }));
            } catch (_) {}

            // Even if first request had error, if duration set, retry rotation
            setupAutoRotation(container, endpoint, headers, width, height, placementId, durationSec);
        });
    }

    function setupAutoRotation(container, endpoint, headers, width, height, placementId, durationSec) {
        // Clear any prior rotation timer
        if (container._vistaraRotateTimer) {
            clearInterval(container._vistaraRotateTimer);
            container._vistaraRotateTimer = null;
        }

        if (durationSec <= 0) return;

        let isHovered = false;
        if (!container._vistaraHoverAttached) {
            container.addEventListener('mouseenter', () => { isHovered = true; });
            container.addEventListener('mouseleave', () => { isHovered = false; });
            container._vistaraHoverAttached = true;
        }

        container._vistaraRotateTimer = setInterval(() => {
            // Pause rotation on hover or background tab
            if (isHovered || document.visibilityState === 'hidden') return;

            const rotateEndpoint = `${endpoint}&_t=${Date.now()}`;
            fetch(rotateEndpoint, {
                method: 'GET',
                headers: headers,
                mode: 'cors'
            })
            .then(res => res.json())
            .then(response => {
                if (response.success && response.data && response.data.status === 'FILLED') {
                    rotateToAd(container, response.data, width, height);
                    try {
                        window.dispatchEvent(new CustomEvent('vistara:rotate', {
                            detail: { placementId, ad: response.data, duration: durationSec }
                        }));
                    } catch (_) {}
                }
            })
            .catch(err => {
                console.debug('[Vistara Ads] Rotation cycle skip:', err.message);
            });
        }, durationSec * 1000);
    }

    function handleNoFill(container, placementId, width, height) {
        if (container.dataset.vistaraDemo === 'true') {
            renderDemoFallback(container, placementId, width, height);
        } else {
            container.style.display = 'none';
        }
    }

    function renderDemoFallback(container, placementId, width, height) {
        container.style.width = width + 'px';
        container.style.height = height + 'px';
        container.style.display = 'block';
        container.innerHTML = `
            <div style="width:100%;height:100%;box-sizing:border-box;border:2px dashed #93c5fd;background:linear-gradient(135deg, #eff6ff 0%, #dbeafe 100%);border-radius:8px;display:flex;flex-direction:column;align-items:center;justify-content:center;padding:12px;font-family:system-ui,-apple-system,sans-serif;color:#1e40af;text-align:center;">
                <div style="font-size:11px;font-weight:700;text-transform:uppercase;letter-spacing:0.5px;color:#2563eb;margin-bottom:4px;">Vistara Ads Demo Test Bed</div>
                <div style="font-size:13px;font-weight:600;color:#1e293b;">Placement: ${placementId}</div>
                <div style="font-size:11px;color:#64748b;margin-top:2px;">Size: ${width}x${height} | CPM Floor: ₹10.00</div>
                <div style="margin-top:8px;font-size:10px;background:#2563eb;color:#fff;padding:3px 10px;border-radius:12px;font-weight:600;">Engine Ready</div>
            </div>
        `;
    }

    function renderAd(container, adData, width, height) {
        container.innerHTML = '';
        container.style.width = width + 'px';
        container.style.height = height + 'px';
        container.style.position = 'relative';
        container.style.display = 'block';

        const iframe = document.createElement('iframe');
        iframe.width = width;
        iframe.height = height;
        iframe.frameBorder = '0';
        iframe.scrolling = 'no';
        iframe.sandbox = 'allow-scripts allow-popups allow-same-origin';
        iframe.style.border = 'none';
        iframe.style.overflow = 'hidden';
        iframe.style.display = 'block';
        iframe.style.width = width + 'px';
        iframe.style.height = height + 'px';

        container.appendChild(iframe);

        const doc = iframe.contentWindow.document;
        doc.open();
        doc.write(`
            <!DOCTYPE html>
            <html>
            <head>
                <meta charset="utf-8">
                <base target="_blank">
                <style>
                    body, html { margin:0; padding:0; width:100%; height:100%; overflow:hidden; }
                </style>
            </head>
            <body>
                ${adData.creative.html}
            </body>
            </html>
        `);
        doc.close();

        // Viewability Beacon via IntersectionObserver (50% for 1 second)
        if ('IntersectionObserver' in window && adData.impressionUrl) {
            let timer = null;
            const observer = new IntersectionObserver((entries) => {
                entries.forEach(entry => {
                    if (entry.isIntersecting && entry.intersectionRatio >= 0.5) {
                        if (!timer) {
                            timer = setTimeout(() => {
                                fireImpression(adData.impressionUrl, adData.placementId);
                                observer.disconnect();
                            }, 1000);
                        }
                    } else {
                        if (timer) {
                            clearTimeout(timer);
                            timer = null;
                        }
                    }
                });
            }, { threshold: [0.5] });

            observer.observe(container);
        } else if (adData.impressionUrl) {
            fireImpression(adData.impressionUrl, adData.placementId);
        }
    }

    function rotateToAd(container, adData, width, height) {
        const oldIframe = container.querySelector('iframe');
        if (!oldIframe) {
            renderAd(container, adData, width, height);
            return;
        }

        // Create new iframe on top with smooth opacity cross-fade
        const newIframe = document.createElement('iframe');
        newIframe.width = width;
        newIframe.height = height;
        newIframe.frameBorder = '0';
        newIframe.scrolling = 'no';
        newIframe.sandbox = 'allow-scripts allow-popups allow-same-origin';
        newIframe.style.border = 'none';
        newIframe.style.overflow = 'hidden';
        newIframe.style.position = 'absolute';
        newIframe.style.top = '0';
        newIframe.style.left = '0';
        newIframe.style.width = width + 'px';
        newIframe.style.height = height + 'px';
        newIframe.style.opacity = '0';
        newIframe.style.transition = 'opacity 0.4s ease-in-out';
        newIframe.style.zIndex = '2';

        container.appendChild(newIframe);

        const doc = newIframe.contentWindow.document;
        doc.open();
        doc.write(`
            <!DOCTYPE html>
            <html>
            <head>
                <meta charset="utf-8">
                <base target="_blank">
                <style>
                    body, html { margin:0; padding:0; width:100%; height:100%; overflow:hidden; }
                </style>
            </head>
            <body>
                ${adData.creative.html}
            </body>
            </html>
        `);
        doc.close();

        // Animate fade-in
        requestAnimationFrame(() => {
            newIframe.style.opacity = '1';
            setTimeout(() => {
                if (oldIframe && oldIframe.parentNode === container) {
                    container.removeChild(oldIframe);
                }
                newIframe.style.position = 'relative';
                newIframe.style.zIndex = '1';
            }, 450);
        });

        // Fire impression beacon for newly rotated creative
        if (adData.impressionUrl) {
            fireImpression(adData.impressionUrl, adData.placementId);
        }
    }

    function fireImpression(url, placementId) {
        const beacon = new Image(1, 1);
        beacon.src = url;
        try {
            window.dispatchEvent(new CustomEvent('vistara:impression', { detail: { placementId, url } }));
        } catch (_) {}
    }

    function scanDom() {
        const containers = document.querySelectorAll('.vistara-ad[data-vistara-placement]');
        containers.forEach(initPlacement);
    }

    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', scanDom);
    } else {
        scanDom();
    }

    window.VistaraAds = {
        refresh: function(force) {
            const containers = document.querySelectorAll('.vistara-ad[data-vistara-placement]');
            if (force) {
                containers.forEach(c => {
                    if (c._vistaraRotateTimer) {
                        clearInterval(c._vistaraRotateTimer);
                        c._vistaraRotateTimer = null;
                    }
                    delete c.dataset.vistaraLoaded;
                    c.innerHTML = '';
                    c.style.display = '';
                });
            }
            containers.forEach(initPlacement);
        },
        setDuration: function(seconds) {
            const containers = document.querySelectorAll('.vistara-ad[data-vistara-placement]');
            containers.forEach(c => {
                c.dataset.vistaraDuration = seconds;
                delete c.dataset.vistaraLoaded;
                if (c._vistaraRotateTimer) {
                    clearInterval(c._vistaraRotateTimer);
                    c._vistaraRotateTimer = null;
                }
                initPlacement(c);
            });
        },
        baseUrl: BASE_URL
    };
})();
