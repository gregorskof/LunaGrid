'use strict';
const menu = document.getElementById('menuToggle');
const links = document.getElementById('navlinks');
menu?.addEventListener('click', () => {
  const open = links.classList.toggle('is-open');
  menu.setAttribute('aria-expanded', String(open));
  menu.setAttribute('aria-label', open ? 'Close navigation' : 'Open navigation');
});
links?.querySelectorAll('a').forEach(link => link.addEventListener('click', () => {
  links.classList.remove('is-open');
  menu?.setAttribute('aria-expanded', 'false');
  menu?.setAttribute('aria-label', 'Open navigation');
}));
const preview = document.getElementById('themePreview');
const labels = [...preview.querySelectorAll('[data-sl]')].map(element => ({
  element, en: element.textContent, sl: element.dataset.sl
}));

document.querySelectorAll('.theme-switcher').forEach(group => {
  const options = group.querySelectorAll('button');
  options.forEach(button => button.addEventListener('click', () => {
    const { language, theme } = button.dataset;
    if (language) {
      preview.lang = language;
      labels.forEach(label => { label.element.textContent = label[language]; });
    } else {
      preview.classList.toggle('is-dark', theme === 'dark');
    }
    options.forEach(option => {
      option.classList.toggle('selected', option === button);
      option.setAttribute('aria-pressed', String(option === button));
    });
  }));
});
document.getElementById('year').textContent = new Date().getFullYear();

// Respect reduced motion and preserve full content for users without JS.
const reducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)');
if (!reducedMotion.matches && 'IntersectionObserver' in window) {
  const revealItems = document.querySelectorAll('.section-heading, .feature-card, .toolkit-heading, .toolkit-card, .toolkit-footer, .statement-inner, .experience-text, .experience-panel, .step, .faq-grid, .download-inner');
  const observer = new IntersectionObserver((entries, instance) => {
    entries.forEach(entry => {
      if (!entry.isIntersecting) return;
      entry.target.classList.add('motion-visible');
      instance.unobserve(entry.target);
    });
  }, { threshold: 0.08, rootMargin: '0px 0px -25px 0px' });
  revealItems.forEach(node => {
    node.classList.add('motion-reveal');
    observer.observe(node);
  });
  document.documentElement.classList.add('has-motion');
}
