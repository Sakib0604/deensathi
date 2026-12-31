// Starts the offline copy (sw.js). Only in web app builds, not in the panel.
if ('serviceWorker' in navigator) {
  addEventListener('load', async () => {
    try {
      await navigator.serviceWorker.register('sw.js', { updateViaCache: 'none' });
      const { active } = await navigator.serviceWorker.ready;
      active.postMessage({
        saveData: navigator.connection?.saveData === true,
        loaded: performance.getEntriesByType('resource').map((entry) => entry.name),
      });
      // Asks the browser not to clear the user's data when space runs low.
      if (matchMedia('(display-mode: standalone)').matches) await navigator.storage?.persist?.();
    } catch (e) {
      console.warn('No offline copy', e);
    }
  });
}
