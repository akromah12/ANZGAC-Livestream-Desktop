/* Panel dialogs with SweetAlert2 (vendor/sweetalert2.all.min.js, kept locally so it works offline).
   UI.alert(text, icon)        message box            icon: 'info' | 'warning' | 'error' | 'success'
   UI.confirm(text, okText)    -> true / false         red "delete" style when okText starts with "Delete"
   UI.prompt(title, value)     -> text, or null if cancelled
   UI.toast(text, icon)        small note in the corner that fades away
   Falls back to the browser's own boxes if SweetAlert2 did not load. */
(function () {
  const css = `
  .swal2-popup.anz { background: #0a2318; color: #f5f1e6; border: 1px solid rgba(245,241,230,.14); border-top: 4px solid #ffc23d; border-radius: 0; font-family: Montserrat, "Segoe UI", sans-serif; }
  .swal2-popup.anz .swal2-title { color: #f5f1e6; font-size: 22px; font-weight: 800; }
  .swal2-popup.anz .swal2-html-container { color: rgba(245,241,230,.85); font-size: 15px; line-height: 1.5; }
  .swal2-popup.anz .swal2-input { background: #04120b; border: 1px solid rgba(245,241,230,.2); color: #f5f1e6; border-radius: 0; font-family: inherit; box-shadow: none; }
  .swal2-popup.anz .swal2-input:focus { border-color: #12924a; box-shadow: 0 0 0 2px rgba(18,146,74,.35); }
  .swal2-popup.anz .swal2-actions button { border-radius: 0; font-family: inherit; font-weight: 700; letter-spacing: .06em; padding: 10px 22px; }
  .swal2-popup.anz .swal2-confirm { background: #12924a !important; }
  .swal2-popup.anz .swal2-confirm.danger { background: #8a2230 !important; }
  .swal2-popup.anz .swal2-cancel { background: #2c4a3a !important; }
  .swal2-popup.anz .swal2-icon.swal2-warning { border-color: #ffc23d; color: #ffc23d; }
  .swal2-popup.anz .swal2-icon.swal2-info { border-color: #4cc978; color: #4cc978; }
  .swal2-popup.anz .swal2-icon.swal2-success .swal2-success-ring { border-color: rgba(76,201,120,.35); }
  .swal2-popup.anz .swal2-icon.swal2-success [class^=swal2-success-line] { background: #4cc978; }
  .swal2-popup.anz.swal2-toast { border-top-width: 3px; }
  .swal2-container.swal2-backdrop-show { background: rgba(0,8,4,.6); }`;
  document.head.insertAdjacentHTML('beforeend', '<style>' + css + '</style>');
  const S = () => window.Swal;
  const base = { customClass: { popup: 'anz' }, buttonsStyling: true, focusConfirm: true, returnFocus: true };
  window.UI = {
    async alert(text, icon) {
      if (!S()) { window.alert(text); return; }
      await S().fire(Object.assign({}, base, { text, icon: icon || 'info', confirmButtonText: 'OK' }));
    },
    async confirm(text, okText) {
      if (!S()) return window.confirm(text);
      const danger = /^delete/i.test(okText || '');
      const r = await S().fire(Object.assign({}, base, { text, icon: danger ? 'warning' : 'question', showCancelButton: true,
        confirmButtonText: okText || 'OK', cancelButtonText: 'Cancel', reverseButtons: true, focusCancel: danger,
        customClass: { popup: 'anz', confirmButton: danger ? 'danger' : '' } }));
      return !!r.isConfirmed;
    },
    async prompt(title, value) {
      if (!S()) { const v = window.prompt(title, value || ''); return v === null ? null : v.trim(); }
      const r = await S().fire(Object.assign({}, base, { title, input: 'text', inputValue: value || '', showCancelButton: true,
        confirmButtonText: 'Save', cancelButtonText: 'Cancel', reverseButtons: true,
        inputValidator: v => (!v || !v.trim()) ? 'Please type a name' : undefined }));
      return r.isConfirmed ? r.value.trim() : null;
    },
    toast(text, icon) {
      if (!S()) return;
      S().fire({ toast: true, position: 'bottom-end', timer: 2200, showConfirmButton: false, timerProgressBar: true,
        icon: icon || 'success', title: text, customClass: { popup: 'anz' } });
    },
  };
})();
