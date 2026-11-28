/*

This is a manual implementation of Weglot for two main reasons:

Weglot's full features require a public API key, exposed in the source code by default.

Weglot has turned off the JavaScript injection for our project so that this code isn't injected.

This manual implementation obscures the key by one "layer", linked as an external script, so that it isn't directly discoverable by inspecting the page source code.

*/

(function() {
    const script = document.createElement('script');
    script.type = 'text/javascript';
    script.src = 'https://cdn.weglot.com/weglot.min.js?api_key=wg_72541dd0c0e63359b4c7d5c8185e2e625';
    script.async = true;
    document.head.appendChild(script);
})();

