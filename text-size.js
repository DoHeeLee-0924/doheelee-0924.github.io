const root = document.documentElement;
const menu = document.querySelector('.nav');
const storageKey = 'portfolio-text-size';
const sizes = ['small', 'medium', 'large'];
const korean = root.lang === 'ko';
const labels = korean ? ['작게', '보통', '크게'] : ['Small', 'Medium', 'Large'];

function createPicker(label, options) {
  const picker = document.createElement('details');
  picker.className = 'nav-picker';

  const trigger = document.createElement('summary');
  trigger.setAttribute('aria-label', label);
  const text = document.createElement('span');
  text.textContent = label;
  const compact = document.createElement('span');
  compact.className = 'text-size-compact';
  compact.setAttribute('aria-hidden', 'true');
  compact.textContent = 'Aa';
  trigger.append(text, compact);
  options.className = 'picker-options';
  picker.append(trigger, options);
  return picker;
}

const sizeOptions = document.createElement('span');
const sizePicker = createPicker(korean ? '글씨 크기' : 'Text size', sizeOptions);
sizePicker.classList.add('text-size');
const mobile = matchMedia('(max-width: 640px)');

let activeSize = sizes[0];
try {
  const saved = localStorage.getItem(storageKey);
  if (sizes.includes(saved)) activeSize = saved;
} catch {
  // The buttons still work when browser storage is unavailable.
}
root.dataset.textSize = activeSize;

sizes.forEach((size, index) => {
  const button = document.createElement('button');
  button.type = 'button';
  button.textContent = labels[index];
  button.dataset.size = size;
  button.setAttribute('aria-pressed', size === activeSize);
  button.addEventListener('click', () => {
    root.dataset.textSize = size;
    for (const option of sizeOptions.children) {
      option.setAttribute('aria-pressed', option === button);
    }
    sizePicker.open = false;
    sizePicker.querySelector('summary').focus();
    try {
      localStorage.setItem(storageKey, size);
    } catch {
      // Keep the setting active on the current page.
    }
  });
  sizeOptions.append(button);
});

const languages = menu.querySelector('.language-switch');
const languageLink = languages.querySelector('a');
const pageLinks = languages.parentElement;
const preferences = document.createElement('span');
preferences.className = 'nav-preferences';
languages.replaceWith(preferences);

function syncPickerLayout() {
  if (mobile.matches) {
    menu.querySelector('.brand').after(preferences);
    preferences.append(sizePicker, languageLink);
  } else {
    pageLinks.append(preferences);
    preferences.append(languageLink, sizePicker);
  }
  sizePicker.open = false;
}

syncPickerLayout();
mobile.addEventListener('change', syncPickerLayout);

function fitSizeOptions() {
  if (!sizePicker.open) return;
  sizeOptions.style.removeProperty('--picker-shift');
  const {left, right} = sizeOptions.getBoundingClientRect();
  const shift = Math.max(0, 8 - left) - Math.max(0, right - root.clientWidth + 8);
  sizeOptions.style.setProperty('--picker-shift', shift + 'px');
}

sizePicker.addEventListener('toggle', fitSizeOptions);
window.addEventListener('resize', fitSizeOptions);

document.addEventListener('click', event => {
  if (!sizePicker.contains(event.target)) sizePicker.open = false;
});

sizePicker.addEventListener('keydown', event => {
  if (event.key === 'Escape' && sizePicker.open) {
    sizePicker.open = false;
    sizePicker.querySelector('summary').focus();
  }
});
