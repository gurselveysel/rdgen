/* GO Destek presentation for the native MeshCentral sign-in page. */
(function () {
  'use strict';
  const invitation = 'UzemGO destek ekibindeyseniz kurum hesabınızla oturum açın.';
  function render() {
    const table = document.getElementById('centralTable');
    const cell = document.getElementById('logincell');
    const panel = document.getElementById('loginpanel');
    const welcome = document.getElementById('welcomeText');
    if (!document.body.matches('.login') || !document.getElementById('backgroundImage') ||
        !table || !cell || !panel || !welcome || document.getElementById('go-entry')) return;

    const shell = document.createElement('main');
    shell.id = 'go-entry';
    const column = document.createElement('div');
    column.className = 'go-column';
    const brand = document.createElement('header');
    brand.className = 'go-brand';
    const logo = document.createElement('img');
    logo.src = 'images/go-destek/uzemgo-logo.png';
    logo.alt = 'UzemGO';
    logo.width = 154;
    brand.append(logo);
    const art = document.createElement('div');
    art.className = 'go-studio';
    art.setAttribute('aria-hidden', 'true');

    table.before(shell);
    shell.append(column, art);
    column.append(brand, table);

    const intro = document.createElement('header');
    intro.className = 'go-heading';
    const category = document.createElement('p');
    category.textContent = 'Uzaktan destek';
    const title = document.createElement('h1');
    title.textContent = 'GO Destek';
    intro.append(category, title);
    cell.prepend(intro);

    function updateInvitation() {
      // MeshCentral populates this element during the window load event.
      const text = welcome.textContent.trim();
      if (!text || text.includes('Yalnızca yetkili UzemGO personeli içindir.')) welcome.textContent = invitation;
    }
    panel.prepend(welcome);
    updateInvitation();
    if (document.readyState !== 'complete') {
      window.addEventListener('load', () => queueMicrotask(updateInvitation), { once: true });
    }

    for (const [id, fallback] of [['username', 'Kullanıcı adı'], ['password', 'Parola']]) {
      const input = document.getElementById(id);
      if (!input || input.labels.length) continue;
      const label = document.createElement('label');
      label.htmlFor = id;
      label.textContent = input.title || input.placeholder || fallback;
      input.before(label);
    }

    const help = document.createElement('div');
    help.className = 'go-help';
    const caption = document.createElement('span');
    caption.textContent = 'Uzaktan destek mi alacaksınız?';
    const link = document.createElement('a');
    link.href = 'baglan/';
    link.textContent = 'GO Bağlan’ı aç';
    const arrow = document.createElement('span');
    arrow.setAttribute('aria-hidden', 'true');
    arrow.textContent = ' ↗';
    link.append(arrow);
    help.append(caption, link);
    panel.append(help);
    document.body.classList.add('go-entry-ready');
  }
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', render, { once: true });
  else render();
})();
