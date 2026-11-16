if (!document.querySelector('script[data-id="giacslate-importmap"]')) {
  const map = {
    "imports": {
      "mathlive": "https://esm.sh/mathlive@0.111.4",
      "@cortex-js/compute-engine": "https://esm.sh/@cortex-js/compute-engine@0.192.0"
    }
  };
  const script = document.createElement('script');
  script.type = 'importmap';
  script.setAttribute('data-id', 'giacslate-importmap');
  script.textContent = JSON.stringify(map);
  document.head.appendChild(script);
}
