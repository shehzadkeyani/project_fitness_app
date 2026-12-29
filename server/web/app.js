'use strict';
// The content manager. Plain JavaScript, so there is nothing to build.

const KINDS = { strength: 'Strength', cardio: 'Cardio', yoga: 'Yoga', tai_chi: 'Tai Chi', pilates: 'Pilates', mobility: 'Warm-up and stretching' };
// The job an exercise does. Exercises with the same job can replace each other.
const SLOTS = {
  strength: { squat: 'Squat', hinge: 'Hip hinge', lunge: 'Lunge', glute: 'Glutes', legCurl: 'Leg curl', legExtension: 'Leg extension', calves: 'Calves', pushFlat: 'Push forward', pushUp: 'Push overhead', pullFlat: 'Row', pullDown: 'Pull down', chest: 'Chest', shoulder: 'Side shoulder', rearShoulder: 'Rear shoulder', biceps: 'Biceps', triceps: 'Triceps', core: 'Core' },
  cardio: { steady: 'Cardio' },
  yoga: { settle: 'Settling in', wake: 'Waking up', standing: 'Standing', balance: 'Balance', floor: 'On the floor', backbend: 'Backbend', twist: 'Twist', fold: 'Forward fold', rest: 'Final rest' },
  tai_chi: { form: 'Section of the form' },
  pilates: { mat: 'On the mat' },
  mobility: { raise: 'Getting warm', loosen: 'Loosening joints', stretch: 'Stretch' },
};
const LEVELS = { 1: 'Beginner', 2: 'Intermediate', 3: 'Advanced' };
const MUSCLES = { chest: 'Chest', back: 'Back', shoulders: 'Shoulders', biceps: 'Biceps', triceps: 'Triceps', core: 'Core', glutes: 'Glutes', quads: 'Front of thigh', hamstrings: 'Back of thigh', calves: 'Calves', hips: 'Hips' };
const AREAS = { neck: 'Neck', shoulders: 'Shoulders', elbows: 'Elbows', wrists: 'Wrists', lower_back: 'Lower back', hips: 'Hips', knees: 'Knees', ankles: 'Ankles' };
const GEAR = { full_gym: 'Full gym only', dumbbells: 'Dumbbells', barbell: 'Barbell', bands: 'Bands', kettlebell: 'Kettlebell', pull_up_bar: 'Pull-up bar' };
const LOADS = { none: 'Body weight', barbell: 'Barbell', dumbbells: 'Two dumbbells', single: 'One dumbbell or kettlebell', machine: 'Machine or cable', band: 'Band' };
const FOCUS = { strength: 'Strength', flexibility: 'Flexibility', relaxation: 'Relaxation' };
const LICENSES = ['Our own video', 'Public domain (US government)', 'Pexels license', 'CC BY 4.0', 'CC BY-SA 4.0', 'Written permission from the owner'];
// Recipes.
const MEALS = { breakfast: 'Breakfast', lunch: 'Lunch', dinner: 'Dinner', snack: 'Snack' };
const AISLES = { produce: 'Fruit and vegetables', protein: 'Meat, fish and tofu', dairy: 'Dairy and eggs', grains: 'Bread, grains and pasta', pantry: 'Cans, nuts and oils', frozen: 'Frozen', spices: 'Herbs, spices and sauces' };
const ALLERGENS = { milk: 'Milk', egg: 'Eggs', fish: 'Fish', shellfish: 'Shellfish', tree_nuts: 'Tree nuts', peanuts: 'Peanuts', wheat: 'Wheat', soy: 'Soy', sesame: 'Sesame' };
const YES_NO = { yes: 'Yes', no: 'No' };
const ROLES = { owner: 'Owner: everything', editor: 'Editor: add and change drafts', reviewer: 'Reviewer: confirm safety and diet answers' };
const FIELD_NAMES = { id: 'Name', name: 'Name', kind: 'Type', slot: 'Job', level: 'Level', cues: 'Instructions', seconds: 'Seconds', muscles: 'Muscles', load: 'Weight', each_side: 'Sides', pregnancy_safe: 'Pregnancy', gentle: 'Gentle', strains: 'Body areas', gear: 'Equipment', max_reps: 'Most reps', easier: 'Easier version', focus: 'Yoga focus', video: 'Video', web_video: 'Video from the web', check: 'Safety', slots: 'Meals', ingredients: 'Ingredients', steps: 'Steps', minutes: 'Minutes', servings: 'Servings', vegetarian: 'Vegetarian', vegan: 'Vegan', halal: 'Halal', allergens: 'Allergens' };
// What differs between the two kinds of content.
const CONTENT = {
  exercise: { path: '/exercises', page: 'exercises', one: 'exercise', a: 'an exercise', many: 'Exercises', expert: 'trainer', answers: 'safety answers', past: 'Past workouts' },
  recipe: { path: '/recipes', page: 'recipes', one: 'recipe', a: 'a recipe', many: 'Recipes', expert: 'dietitian', answers: 'diet answers', past: 'Meals already planned' },
};
const CHUNK = 4 * 1024 * 1024;
const MAX_BYTES = 500 * 1024 * 1024;

const root = document.getElementById('app');
let settings;
let session = JSON.parse(sessionStorage.getItem('session') || 'null');
let me;
let leaving = null; // Asks before unsaved changes are lost.

/** Builds an element. Text is always set as text, never as HTML. */
function h(tag, props = {}, ...children) {
  const element = document.createElement(tag);
  for (const [name, value] of Object.entries(props)) {
    if (value === null || value === undefined || value === false) continue;
    if (name.startsWith('on')) element.addEventListener(name.slice(2), value);
    else if (name in element && name !== 'list') element[name] = value;
    else element.setAttribute(name, value);
  }
  element.append(...children.flat().filter((c) => c !== null && c !== undefined && c !== false));
  return element;
}

let noticeTimer;
function notice(text) {
  document.getElementById('notice').textContent = text;
  clearTimeout(noticeTimer);
  noticeTimer = setTimeout(() => (document.getElementById('notice').textContent = ''), 6000);
}

/** Runs [work] while its button is off, and shows what went wrong. */
function button(label, work, className = '') {
  const b = h('button', { type: 'button', className }, label);
  b.addEventListener('click', async () => {
    b.disabled = true;
    try {
      await work();
    } catch (e) {
      notice(e.message);
    } finally {
      b.disabled = false;
    }
  });
  return b;
}

// Calls ---------------------------------------------------------------------

class CallError extends Error {
  constructor(status, code, message) {
    super(message);
    this.status = status;
    this.code = code;
  }
}

async function request(url, options) {
  let response;
  try {
    response = await fetch(url, options);
  } catch {
    throw new CallError(0, 'offline', 'No connection. Try again in a moment.');
  }
  const body = await response.json().catch(() => ({}));
  if (!response.ok) {
    throw new CallError(response.status, body.code, body.message || body.msg || body.error_description || 'Something went wrong. Try again.');
  }
  return body;
}

const auth = (path, method = 'POST', body) =>
  request(settings.auth_url + path, {
    method,
    headers: {
      'content-type': 'application/json',
      ...(settings.auth_key ? { apikey: settings.auth_key } : {}),
      ...(session ? { authorization: `Bearer ${session.access_token}` } : {}),
    },
    body: body && JSON.stringify(body),
  });

function keep(next) {
  session = next && { access_token: next.access_token, refresh_token: next.refresh_token };
  if (session) sessionStorage.setItem('session', JSON.stringify(session));
  else sessionStorage.removeItem('session');
}

let refreshing;
async function api(path, method = 'GET', body, raw = false) {
  const send = () =>
    request('/v1/manage' + path, {
      method,
      headers: { authorization: `Bearer ${session?.access_token}`, ...(raw ? {} : { 'content-type': 'application/json' }) },
      body: raw ? body : body && JSON.stringify(body),
    });
  try {
    return await send();
  } catch (e) {
    if (e.status !== 401 || !session) throw e;
    try {
      // Calls at the same moment share one refresh, because it works once.
      refreshing ??= auth('/token?grant_type=refresh_token', 'POST', { refresh_token: session.refresh_token }).then(keep).finally(() => (refreshing = null));
      await refreshing;
    } catch (failed) {
      if (failed.status === 0) throw failed;
      keep(null);
      throw new CallError(401, 'signed_out', 'Your sign-in has ended. Save your text somewhere, then reload the page.');
    }
    return send();
  }
}

// Signing in ----------------------------------------------------------------

function screen(...children) {
  root.replaceChildren(h('main', { className: 'narrow' }, h('div', { className: 'card form' }, ...children)));
  root.querySelector('input')?.focus();
}

function askForm(label, input, action, work, ...rest) {
  const problem = h('div', { className: 'problem', role: 'alert' });
  const submit = h('button', { className: 'main', type: 'submit' }, action);
  return h(
    'form',
    {
      className: 'form',
      onsubmit: async (e) => {
        e.preventDefault();
        submit.disabled = true;
        problem.textContent = '';
        try {
          await work(input.value.trim());
        } catch (error) {
          problem.textContent = error.message;
        } finally {
          submit.disabled = false;
        }
      },
    },
    h('label', { className: 'field' }, label, input),
    problem,
    submit,
    ...rest.filter(Boolean),
  );
}

const codeInput = () => h('input', { type: 'text', inputMode: 'numeric', autocomplete: 'one-time-code', required: true, maxLength: 10 });

function showSignIn() {
  const email = h('input', { type: 'email', autocomplete: 'email', required: true });
  screen(
    h('h1', {}, 'Content manager'),
    askForm('Email', email, 'Email me a code', async (address) => {
      await auth('/otp', 'POST', { email: address, create_user: true });
      screen(
        h('h1', {}, 'Check your email'),
        h('p', {}, `We sent a code to ${address}.`),
        askForm('Code', codeInput(), 'Sign in', async (code) => {
          keep(await auth('/verify', 'POST', { type: 'email', email: address, token: code }));
          await open();
        }),
        h('button', { className: 'link', type: 'button', onclick: showSignIn }, 'Use another address'),
      );
    }),
  );
}

async function showSecondStep() {
  const user = await auth('/user', 'GET');
  const factors = (user.factors || []).filter((f) => f.factor_type === 'totp');
  let factor = factors.find((f) => f.status === 'verified');
  const intro = [];
  if (!factor) {
    for (const old of factors) await auth(`/factors/${old.id}`, 'DELETE');
    factor = await auth('/factors', 'POST', { factor_type: 'totp', friendly_name: 'Authenticator app' });
    const code = factor.totp.qr_code;
    intro.push(
      h('p', {}, 'Set up an authenticator app once, such as Google Authenticator or the one in your password manager. Scan this picture with it.'),
      h('img', { className: 'qr', alt: 'QR code for your authenticator app', src: code.startsWith('<') ? 'data:image/svg+xml;utf8,' + encodeURIComponent(code) : code }),
      h('p', { className: 'quiet' }, `Or type this in: ${factor.totp.secret}`),
    );
  }
  screen(
    h('h1', {}, 'Second step'),
    ...intro,
    askForm('Code from your authenticator app', codeInput(), 'Continue', async (code) => {
      const challenge = await auth(`/factors/${factor.id}/challenge`, 'POST', {});
      keep(await auth(`/factors/${factor.id}/verify`, 'POST', { challenge_id: challenge.id, code }));
      await open();
    }),
    signOutButton(),
  );
}

function signOutButton() {
  return button('Sign out', async () => {
    if (leaving && !leaving()) return;
    await auth('/logout?scope=local').catch(() => {});
    keep(null);
    leaving = null;
    location.hash = '';
    showSignIn();
  }, 'link');
}

async function open() {
  if (!session) return showSignIn();
  try {
    me = await api('/me');
  } catch (e) {
    if (e.code === 'second_step') return showSecondStep();
    if (e.status === 401) return showSignIn();
    return screen(h('h1', {}, 'Content manager'), h('p', {}, e.message), button('Try again', open, 'main'), signOutButton());
  }
  await route();
}

const can = {
  edit: () => me.role !== 'reviewer',
  check: () => me.role !== 'editor',
  publish: () => me.role === 'owner',
};

// Pages ---------------------------------------------------------------------

async function route() {
  leaving = null;
  document.getElementById('notice').textContent = '';
  const [page, id] = location.hash.slice(1).split('/');
  try {
    if (CONTENT[page] && id) await showEditor(page, decodeURIComponent(id));
    else if (page === 'new') showNew(id === 'recipe' ? 'recipe' : 'exercise');
    else if (page === 'recipes') await showLibrary('recipe');
    else if (page === 'people' && can.publish()) await showPeople();
    else await showLibrary('exercise');
  } catch (e) {
    layout(h('div', { className: 'card' }, h('p', {}, e.message), button('Try again', route)));
  }
  window.scrollTo(0, 0);
}

let quiet = false;
let lastHash = location.hash;
window.addEventListener('hashchange', () => {
  if (quiet) return (quiet = false);
  if (!me) return;
  if (leaving && !leaving()) {
    quiet = true;
    location.hash = lastHash;
    return;
  }
  lastHash = location.hash;
  route();
});
window.addEventListener('beforeunload', (e) => {
  if (leaving?.unsaved) e.preventDefault();
});

function layout(...children) {
  root.replaceChildren(
    h(
      'header',
      { className: 'top' },
      h('strong', {}, 'Content manager'),
      ...Object.values(CONTENT).map((c) => h('a', { href: `#${c.page}` }, c.many)),
      can.publish() && h('a', { href: '#people' }, 'People'),
      h('span', { className: 'quiet' }, me.email),
      signOutButton(),
    ),
    h('main', {}, ...children),
  );
}

const newFilters = () => ({ text: '', kind: '', state: '' });
const filters = { exercise: newFilters(), recipe: newFilters() };
const STATES = {
  '': ['All', () => true],
  video: ['No video yet', (e) => e.live && !e.video && !e.hidden],
  draft: ['Drafts', (e) => e.draft],
  check: ['Not checked by an expert', (e) => !e.checked && !e.hidden],
  hidden: ['Hidden', (e) => e.hidden],
};

async function showLibrary(kind) {
  const about = CONTENT[kind];
  const recipes = kind === 'recipe';
  const chosen = filters[kind];
  const { items } = await api(about.path);
  const body = h('tbody');
  const count = h('p', { className: 'quiet', role: 'status' });
  const types = recipes ? MEALS : KINDS;
  const heads = recipes ? ['Name', 'Meals', 'Calories', 'Diet', 'Status'] : ['Name', 'Type', 'Level', 'Video', 'Status'];
  const cells = recipes
    ? (e) => [(e.slots || []).map((s) => MEALS[s]).join(', '), e.calories ? Math.round(e.calories) : '', e.vegan ? 'Vegan' : e.vegetarian ? 'Vegetarian' : '']
    : (e) => [KINDS[e.kind] || '', LEVELS[e.level] || '', e.video ? 'Yes' : h('span', { className: 'quiet' }, 'No')];
  const draw = () => {
    const words = chosen.text.toLowerCase();
    const shown = items.filter((e) => e.name.toLowerCase().includes(words) && (!chosen.kind || (recipes ? (e.slots || []).includes(chosen.kind) : e.kind === chosen.kind)) && STATES[chosen.state][1](e));
    count.textContent = `${shown.length} of ${items.length} ${about.page}.${recipes ? '' : ` ${items.filter((e) => e.video).length} have a video.`}`;
    body.replaceChildren(
      ...shown.map((e) =>
        h(
          'tr',
          {},
          h('td', {}, h('a', { href: `#${kind}/${encodeURIComponent(e.id)}` }, e.name)),
          ...cells(e).map((c) => h('td', {}, c)),
          h('td', {}, h('span', { className: 'row' }, e.hidden ? h('span', { className: 'tag' }, 'Hidden') : e.live && h('span', { className: 'tag live' }, 'Published'), e.draft && h('span', { className: 'tag draft' }, 'Draft'))),
        ),
      ),
    );
  };
  const pick = (name, options, label) =>
    h('select', { 'aria-label': label, value: chosen[name], onchange: (e) => ((chosen[name] = e.target.value), draw()) }, ...options.map(([value, text]) => h('option', { value, selected: value === chosen[name] }, text)));
  const states = Object.entries(STATES).filter(([k]) => !recipes || k !== 'video');
  layout(
    h('div', { className: 'row' }, h('h1', { className: 'grow' }, about.many), can.edit() && h('button', { className: 'main', type: 'button', onclick: () => (location.hash = `new/${kind}`) }, `Add ${about.a}`)),
    h(
      'div',
      { className: 'card' },
      h(
        'div',
        { className: 'two' },
        h('input', { type: 'search', placeholder: 'Search by name', 'aria-label': 'Search by name', value: chosen.text, oninput: (e) => ((chosen.text = e.target.value), draw()) }),
        pick('kind', [['', recipes ? 'All meals' : 'All types'], ...Object.entries(types)], recipes ? 'Meal' : 'Type'),
        pick('state', states.map(([k, v]) => [k, v[0]]), 'Show'),
      ),
      count,
      h('div', { className: 'scroll' }, h('table', {}, h('thead', {}, h('tr', {}, ...heads.map((t) => h('th', { scope: 'col' }, t)))), body)),
    ),
  );
  draw();
}

function showNew(content) {
  const about = CONTENT[content];
  const recipe = content === 'recipe';
  const name = h('input', { type: 'text', required: true, maxLength: recipe ? 80 : 60 });
  const kind = h('select', {}, ...Object.entries(KINDS).map(([value, text]) => h('option', { value }, text)));
  layout(
    h(
      'div',
      { className: 'card' },
      h('h1', {}, `Add ${about.a}`),
      askForm(
        'Name',
        name,
        'Continue',
        async (text) => {
          const id = text.toLowerCase().normalize('NFKD').replace(/[^a-z0-9]+/g, '-').replace(/^-+|-+$/g, '').slice(0, 60).replace(/-+$/, '');
          if (!id) throw new Error('Use letters or numbers in the name.');
          const { items } = await api(about.path);
          if (items.some((e) => e.id === id)) throw new Error(`There is already ${about.a} with this name.`);
          const type = kind.value;
          await api(`${about.path}/${id}/draft`, 'PUT', {
            data: recipe
              ? { id, name: text, slots: [], ingredients: [], steps: [], minutes: 20, servings: 1, vegetarian: null, vegan: null, halal: null, allergens: null, source: null }
              : { id, name: text, kind: type, slot: Object.keys(SLOTS[type])[0], level: 1, muscles: [], strains: [], gear: [], load: 'none', seconds: type === 'strength' ? null : 40, max_reps: null, each_side: false, cues: [], easier: null, focus: [], pregnancy_safe: null, gentle: null, picture: null, video: null, web_video: null },
          });
          location.hash = `${content}/${id}`;
        },
        !recipe && h('label', { className: 'field' }, 'Type', kind),
      ),
    ),
  );
}

// Editor --------------------------------------------------------------------

async function showEditor(kind, id) {
  const about = CONTENT[kind];
  const recipe = kind === 'recipe';
  const path = `${about.path}/${encodeURIComponent(id)}`;
  let state = await api(path);
  let data = structuredClone(state.draft || state.live);
  let dirty = false;
  let uploading = null;
  const editable = can.edit();
  leaving = () => {
    if (!dirty && !uploading) return true;
    if (!confirm(uploading ? 'The video is still uploading. Leave anyway?' : 'Leave without saving your changes?')) return false;
    if (uploading) uploading.stopped = true;
    return true;
  };
  Object.defineProperty(leaving, 'unsaved', { get: () => dirty || uploading !== null });

  const phone = h('div', { className: 'phone', 'aria-label': 'How it looks on a phone' });
  const actions = h('div', { className: 'card form' });
  const form = h('div', { className: 'form' });
  const videoCard = h('section', { className: 'card form' });
  const webCard = h('section', { className: 'card form' });

  const change = (field, value) => {
    data[field] = value;
    dirty = true;
    drawPhone();
    drawActions();
  };

  const field = (name, label, input, hint) => {
    const problem = state.problems.find((p) => p.field === name);
    return h('label', { className: 'field' + (problem ? ' wrong' : '') }, label, hint && h('span', { className: 'hint' }, hint), input, problem && h('span', { className: 'problem' }, `This ${problem.problem}.`));
  };
  const choose = (name, label, options, hint) =>
    field(
      name,
      label,
      h('select', { disabled: !editable, onchange: (e) => change(name, name === 'level' ? Number(e.target.value) : e.target.value) }, ...Object.entries(options).map(([value, text]) => h('option', { value, selected: String(data[name]) === value }, text))),
      hint,
    );
  const chips = (name, label, options, { one = false, hint, read, write } = {}) => {
    const problem = state.problems.find((p) => p.field === name);
    const now = read ? read(data[name]) : data[name];
    return h(
      'fieldset',
      { disabled: !editable },
      h('legend', {}, label),
      hint && h('p', { className: 'hint' }, hint),
      h(
        'div',
        { className: 'chips' },
        ...Object.entries(options).map(([value, text]) =>
          h(
            'label',
            {},
            h('input', {
              type: one ? 'radio' : 'checkbox',
              name,
              value,
              checked: one ? now === value : now.includes(value),
              onchange: (e) => change(name, one ? (write ? write(value) : value) : e.target.checked ? [...(data[name] || []), value] : data[name].filter((v) => v !== value)),
            }),
            text,
          ),
        ),
      ),
      problem && h('span', { className: 'problem' }, `This ${problem.problem}.`),
    );
  };
  const yesNo = (name, label, hint) => chips(name, label, YES_NO, { one: true, hint, read: (v) => (v === true ? 'yes' : v === false ? 'no' : ''), write: (v) => v === 'yes' });
  const numeric = (name, label, min, max, hint) =>
    field(name, label, h('input', { type: 'number', min, max, step: 1, disabled: !editable, value: data[name] ?? '', oninput: (e) => change(name, e.target.value === '' ? null : Math.round(Number(e.target.value))) }), hint);

  // What each matched USDA food is called. Null when it is not in the data.
  const matched = {};
  async function learnFoods() {
    const wanted = [...new Set((data.ingredients || []).map((i) => i.food).filter((f) => f && !(f in matched)))];
    if (!wanted.length) return;
    const { foods } = await api(`/foods?ids=${wanted.join(',')}`);
    for (const f of wanted) matched[f] = null;
    for (const f of foods) matched[Number(f.ref.slice(5))] = f.name;
  }

  function foodSearch(label, choose) {
    const input = h('input', { type: 'search', placeholder: 'For example rolled oats', disabled: !editable });
    const list = h('ul', { className: 'found' });
    let timer;
    let latest = 0;
    input.addEventListener('input', () => {
      clearTimeout(timer);
      timer = setTimeout(async () => {
        const turn = ++latest;
        const text = input.value.trim();
        if (text.length < 2) return list.replaceChildren();
        try {
          const { foods } = await api(`/foods?q=${encodeURIComponent(text)}`);
          if (turn !== latest) return;
          list.replaceChildren(
            ...foods.map((f) => h('li', {}, h('button', { type: 'button', className: 'link', onclick: () => { matched[Number(f.ref.slice(5))] = f.name; choose(f); } }, f.brand ? `${f.name} (${f.brand})` : f.name, h('span', { className: 'quiet' }, ` ${Math.round(f.amounts.calories ?? 0)} kcal in 100 g`)))),
            foods.length ? '' : h('li', { className: 'quiet' }, 'Nothing found. Try one plain word.'),
          );
        } catch (e) {
          notice(e.message);
        }
      }, 250);
    });
    return h('div', { className: 'form' }, h('label', { className: 'field' }, label, input), list);
  }

  /** "1 cup, chopped" is the amount 1 and the unit "cup, chopped". */
  function measured(food) {
    const first = food.portions.find((p) => p.grams > 1);
    const parts = first && /^([\d.]+) (.{1,20})$/.exec(first.label);
    return parts && Number(parts[1]) > 0 ? { amount: Number(parts[1]), unit: parts[2], grams: first.grams } : { amount: 100, unit: 'g', grams: 100 };
  }

  const ingredients = h('section', { className: 'card form' });
  function drawIngredients(open = null) {
    const list = data.ingredients || [];
    const touch = () => change('ingredients', list);
    const problem = state.problems.find((p) => p.field === 'ingredients');
    const number = (item, name, label) =>
      h('input', {
        type: 'number', min: 0, step: 'any', disabled: !editable, 'aria-label': label, value: item[name],
        onchange: (e) => {
          const value = Number(e.target.value) || 0;
          // Twice the amount weighs twice as much.
          if (name === 'amount' && item.amount > 0 && value > 0) item.grams = Math.round((item.grams * value * 10) / item.amount) / 10;
          item[name] = value;
          touch();
          drawIngredients();
        },
      });
    ingredients.replaceChildren(
      h('h2', {}, 'Ingredients'),
      h('p', { className: 'quiet' }, 'Weights are for the whole recipe. Nutrition is worked out from the matched USDA foods when you save.'),
      ...list.map((item, n) =>
        h(
          'div',
          { className: 'ingredient' },
          h('input', { type: 'text', maxLength: 80, disabled: !editable, 'aria-label': 'Name on the shopping list', value: item.name, oninput: (e) => { item.name = e.target.value; touch(); } }),
          number(item, 'amount', 'Amount'),
          h('input', { type: 'text', maxLength: 20, disabled: !editable, 'aria-label': 'Unit', placeholder: 'unit', value: item.unit, oninput: (e) => { item.unit = e.target.value; touch(); } }),
          h('span', { className: 'grams' }, number(item, 'grams', 'Grams'), 'g'),
          h('select', { disabled: !editable, 'aria-label': 'Aisle', onchange: (e) => { item.aisle = e.target.value; touch(); } }, ...Object.entries(AISLES).map(([value, text]) => h('option', { value, selected: item.aisle === value }, text))),
          h('div', { className: 'match' }, h('span', { className: matched[item.food] === null ? 'problem' : 'quiet' }, matched[item.food] === null ? 'Not in the food data' : `USDA: ${matched[item.food] ?? '…'}`), editable && h('button', { type: 'button', className: 'link', onclick: () => drawIngredients(open === n ? null : n) }, 'Change'), editable && h('button', { type: 'button', className: 'link', onclick: () => { list.splice(n, 1); touch(); drawIngredients(); } }, 'Remove')),
          open === n && foodSearch('Match with another food', (f) => { item.food = Number(f.ref.slice(5)); touch(); drawIngredients(); }),
        ),
      ),
      editable && open === null
        ? foodSearch('Add an ingredient', (f) => {
            list.push({ name: f.name.split(',')[0], ...measured(f), aisle: 'pantry', food: Number(f.ref.slice(5)) });
            touch();
            drawIngredients();
          })
        : '',
      problem ? h('span', { className: 'problem' }, `These ${problem.problem}.`) : '',
    );
  }

  function drawRecipe() {
    data.ingredients ||= [];
    const none = h('label', {}, h('input', { type: 'checkbox', checked: data.allergens?.length === 0, onchange: (e) => { change('allergens', e.target.checked ? [] : null); drawRecipe(); } }), 'None of these');
    const allergens = chips('allergens', 'Contains', ALLERGENS, { hint: 'Read the label of every ingredient, sauces too', read: (v) => v || [] });
    allergens.addEventListener('change', (e) => { if (!none.contains(e.target)) none.firstChild.checked = false; });
    allergens.querySelector('.chips').append(none);
    form.replaceChildren(
      h(
        'section',
        { className: 'card form' },
        h('h2', {}, 'Details'),
        field('name', 'Name', h('input', { type: 'text', maxLength: 80, disabled: !editable, value: data.name || '', oninput: (e) => change('name', e.target.value) })),
        chips('slots', 'Meals it suits', MEALS),
        h('div', { className: 'two' }, numeric('minutes', 'Minutes from start to table', 1, 600), numeric('servings', 'Servings', 1, 24, 'How many people one batch feeds')),
        field('steps', 'Steps', h('textarea', { disabled: !editable, value: (data.steps || []).join('\n'), oninput: (e) => change('steps', e.target.value.split('\n').map((t) => t.trim()).filter(Boolean)) }), 'One step on each line, in your own words'),
        field('source', 'Where is it from?', h('input', { type: 'text', maxLength: 500, disabled: !editable, value: data.source || '', oninput: (e) => change('source', e.target.value || null) }), 'Leave empty if it is your own. Otherwise a link and the license'),
      ),
      ingredients,
      h(
        'section',
        { className: 'card form' },
        h('h2', {}, 'Diet and allergens'),
        h('p', { className: 'quiet' }, 'These decide who is offered this recipe. A dietitian confirms a change before it can be published.'),
        yesNo('vegetarian', 'Vegetarian?', 'No meat, fish or gelatin'),
        yesNo('vegan', 'Vegan?', 'Nothing from animals, honey included'),
        yesNo('halal', 'Halal?', 'No pork, alcohol or gelatin'),
        allergens,
      ),
    );
    drawIngredients();
    learnFoods().then(() => drawIngredients()).catch((e) => notice(e.message));
  }

  function drawForm() {
    if (recipe) return drawRecipe();
    const fresh = !state.live;
    const strength = data.kind === 'strength';
    form.replaceChildren(
      h(
        'section',
        { className: 'card form' },
        h('h2', {}, 'Details'),
        field('name', 'Name', h('input', { type: 'text', maxLength: 60, disabled: !editable, value: data.name || '', oninput: (e) => change('name', e.target.value) })),
        fresh &&
          h(
            'div',
            { className: 'two' },
            field('kind', 'Type', h('select', { disabled: !editable, onchange: (e) => { change('kind', e.target.value); change('slot', Object.keys(SLOTS[data.kind])[0]); if (data.kind !== 'strength') change('seconds', data.seconds ?? 40); drawForm(); } }, ...Object.entries(KINDS).map(([value, text]) => h('option', { value, selected: data.kind === value }, text)))),
            choose('slot', 'Job in a workout', SLOTS[data.kind]),
          ),
        field('cues', 'Instructions', h('textarea', { disabled: !editable, value: (data.cues || []).join('\n'), oninput: (e) => change('cues', e.target.value.split('\n').map((t) => t.trim()).filter(Boolean)) }), 'One short step on each line, 3 is best'),
        field('easier', 'Easier version', h('input', { type: 'text', maxLength: 200, disabled: !editable, value: data.easier || '', oninput: (e) => change('easier', e.target.value || null) }), 'Leave empty if there is none'),
        h(
          'div',
          { className: 'two' },
          strength
            ? field('seconds', 'Counted in', h('select', { disabled: !editable, onchange: (e) => { change('seconds', e.target.value === 'reps' ? null : 30); drawForm(); } }, h('option', { value: 'reps', selected: data.seconds === null }, 'Reps'), h('option', { value: 'time', selected: data.seconds !== null }, 'Seconds held')))
            : null,
          data.seconds !== null ? numeric('seconds', 'Seconds', 5, 3600, data.each_side ? 'For each side' : null) : numeric('max_reps', 'Most reps', 1, 100, 'Leave empty for the usual number'),
        ),
        yesNo('each_side', 'Done on one side, then the other?'),
        chips('muscles', 'Muscles', MUSCLES, { hint: 'The first one you choose counts as the main one' }),
        strength && choose('load', 'Weight used', LOADS),
        chips('gear', 'Equipment. Any one of these is enough', GEAR, { hint: 'Choose none if nothing is needed' }),
        data.kind === 'yoga' && chips('focus', 'Kinds of yoga session', FOCUS, { hint: 'Choose none if it suits all' }),
      ),
      h(
        'section',
        { className: 'card form' },
        h('h2', {}, 'Safety'),
        h('p', { className: 'quiet' }, 'These decide who gets this exercise. A trainer confirms a change before it can be published.'),
        choose('level', 'Level', LEVELS),
        chips('strains', 'Body areas it loads', AREAS, { hint: 'People with an injury there will not get this exercise' }),
        yesNo('pregnancy_safe', 'Fine during pregnancy?'),
        yesNo('gentle', 'Gentle enough for a heart condition or a doctor’s limits?'),
      ),
    );
  }

  function drawPhone() {
    if (recipe) {
      const per = data.per_serving || {};
      const grams = (v) => `${Math.round(v ?? 0)} g`;
      return phone.replaceChildren(
        h('h3', {}, data.name || 'No name'),
        h('div', { className: 'quiet' }, `${data.minutes ?? '?'} min, ${data.servings ?? '?'} serving${data.servings === 1 ? '' : 's'}`),
        per.calories
          ? h('p', {}, h('strong', {}, `${Math.round(per.calories)} kcal`), ` a serving. Protein ${grams(per.protein)}, carbs ${grams(per.carbs)}, fat ${grams(per.fat)}.`, dirty ? h('span', { className: 'quiet' }, ' Save to work it out again.') : '')
          : h('p', { className: 'quiet' }, 'Nutrition shows after you save a complete recipe.'),
        h('ul', {}, ...(data.ingredients || []).map((i) => h('li', {}, `${i.amount} ${i.unit} ${i.name}`.replace(/ +/g, ' ')))),
        h('ol', {}, ...(data.steps || []).map((c) => h('li', {}, c))),
      );
    }
    phone.replaceChildren(
      data.video ? h('video', { src: `/v1/media/${data.video}.mp4`, muted: true, loop: true, autoplay: true, playsInline: true, controls: true }) : h('div', { className: 'empty' }, data.web_video ? 'The drawing shows here' : 'No video yet'),
      data.web_video ? h('p', { className: 'watch' }, data.web_video.embed ? '▶ Watch video' : '↗ Watch video', h('span', { className: 'quiet' }, data.web_video.embed ? 'Plays inside the app' : 'Opens the link')) : '',
      h('h3', {}, data.name || 'No name'),
      h('div', { className: 'quiet' }, data.seconds !== null ? `${data.seconds} sec${data.each_side ? ', each side' : ''}` : `3 sets of 10 reps${data.each_side ? ', each side' : ''}`),
      h('ol', {}, ...(data.cues || []).map((c) => h('li', {}, c))),
      data.easier ? h('p', { className: 'quiet' }, `Easier: ${data.easier}`) : '',
    );
  }

  /** Shows what the server now has. */
  function take(next) {
    state = next;
    data = structuredClone(state.draft || state.live);
    dirty = false;
    drawAll();
  }
  const save = async () => take(await api(`${path}/draft`, 'PUT', { data }));

  function drawActions() {
    const open = state.problems.filter((p) => p.field !== 'check');
    const parts = [h('h2', {}, 'Publish')];
    if (dirty) parts.push(h('p', {}, 'You have changes that are not saved.'));
    else if (!state.draft) parts.push(h('p', {}, state.hidden ? 'Hidden. New plans do not use it.' : 'This is what people see now.'));
    else if (open.length) parts.push(h('p', { className: 'warn' }, `To finish: ${open.map((p) => `${FIELD_NAMES[p.field] || p.field} ${p.problem}`).join('. ')}.`));
    if (editable) parts.push(Object.assign(button('Save draft', async () => { await save(); notice('Draft saved. People do not see it yet.'); }, dirty ? 'main' : ''), { disabled: !dirty }));

    if (!dirty && state.needs_check && !open.length) {
      if (state.checked_name) parts.push(h('p', {}, `The ${about.answers} are confirmed by ${state.checked_name}.`));
      else if (can.check()) {
        const name = h('input', { type: 'text', maxLength: 80, required: true });
        parts.push(
          askForm(`Full name of the ${about.expert}`, name, `Confirm the ${about.answers}`, async (text) => take(await api(`${path}/check`, 'POST', { name: text }))),
          h('p', { className: 'quiet' }, `Only confirm if a qualified ${about.expert} has looked at the ${about.answers}.`),
        );
      } else parts.push(h('p', { className: 'warn' }, `A ${about.expert} must confirm the ${about.answers}.`));
    }
    if (!dirty && state.draft && can.publish()) {
      parts.push(Object.assign(button('Publish', async () => { take(await api(`${path}/publish`, 'POST', {})); notice('Published. Apps get it the next time they sync.'); }, 'main'), { disabled: state.problems.length > 0 }));
    }
    if (editable && state.draft) {
      parts.push(
        button('Throw the draft away', async () => {
          if (!confirm('Throw this draft away? What is published stays.')) return;
          await api(`${path}/draft`, 'DELETE');
          dirty = false;
          if (state.live) take(await api(path));
          else location.hash = about.page;
        }, 'link'),
      );
    }
    if (can.publish() && state.live && state.can_hide) {
      parts.push(
        button(state.hidden ? 'Show it again' : 'Hide from new plans', async () => {
          const next = await api(`${path}/hidden`, 'POST', { hidden: !state.hidden });
          state.hidden = next.hidden;
          state.changes = next.changes;
          drawActions();
          drawHistory();
          notice(next.hidden ? `Hidden. ${about.past} still show its name.` : 'New plans can use it again.');
        }, 'link'),
      );
    }
    actions.replaceChildren(...parts);
  }

  const history = h('div', { className: 'card' });
  function drawHistory() {
    const when = (t) => new Date(t).toLocaleString(undefined, { dateStyle: 'medium', timeStyle: 'short' });
    history.replaceChildren(
      h('h2', {}, 'Versions'),
      h(
        'ul',
        { className: 'history' },
        ...state.versions.map((v) =>
          h(
            'li',
            {},
            v.version === 0 ? 'Built in' : `Version ${v.version}, ${when(v.published_at)}`,
            v.version === state.live_version
              ? h('span', { className: 'tag live' }, 'In use')
              : can.publish() &&
                  button('Go back to this', async () => {
                    if (dirty) throw new Error('Save your changes first.');
                    take(await api(`${path}/restore`, 'POST', { version: v.version }));
                    notice('Done. Apps get it the next time they sync.');
                  }, 'link'),
          ),
        ),
      ),
      h('h2', {}, 'Changes'),
      h('ul', { className: 'history' }, ...state.changes.map((c) => h('li', {}, `${c.who} ${c.what}`, h('div', { className: 'quiet' }, when(c.at))))),
    );
  }

  // Video

  async function drawVideo() {
    const parts = [h('h2', {}, 'Video')];
    const video = data.video && !uploading ? await api(`/videos/${data.video}`).catch(() => null) : null;
    if (uploading) {
      parts.push(uploading.label, uploading.bar);
    } else if (editable) {
      const input = h('input', { type: 'file', accept: 'video/*', onchange: (e) => e.target.files[0] && upload(e.target.files[0]) });
      parts.push(
        h('label', { className: 'field' }, data.video ? 'Replace the video' : 'Choose a video from your computer', h('span', { className: 'hint' }, 'Up to 500 MB. If it stops, choose the same file again and it goes on from there. It plays without sound in a loop, so 10 to 30 seconds is best.'), input),
      );
      if (data.video) parts.push(button('Take the video off', async () => { change('video', null); drawVideo(); }, 'link'));
    }
    if (video) {
      const source = h('input', { type: 'text', maxLength: 500, disabled: !editable, value: video.source || '', placeholder: 'A link, or who filmed it' });
      const license = h('input', { type: 'text', maxLength: 500, disabled: !editable, value: video.license || '', list: 'licenses' });
      parts.push(
        h('div', { className: 'two' }, field('video', 'Where is it from?', source), h('label', { className: 'field' }, 'License', license)),
        h('datalist', { id: 'licenses' }, ...LICENSES.map((value) => h('option', { value }))),
      );
      if (editable) {
        parts.push(
          button('Save source and license', async () => {
            await api(`/videos/${video.id}/credit`, 'PUT', { source: source.value, license: license.value });
            const next = await api(path);
            state.problems = next.problems;
            drawActions();
            drawVideo();
            notice('Saved.');
          }),
        );
      }
    }
    videoCard.replaceChildren(...parts);
  }

  // Video from the web

  let found = null; // What the server said about the address in the draft.
  function drawWeb(problem = '') {
    const now = data.web_video;
    const parts = [
      h('h2', {}, 'Video from the web'),
      h('p', { className: 'quiet' }, 'Shows as a “Watch video” button and needs internet. An uploaded video also works offline, and an exercise can have both.'),
    ];
    if (now) {
      const known = found?.url === now.url ? found : null;
      // Only what was embedded before, or what the server just allowed.
      const canEmbed = known ? known.can_embed : now.embed;
      parts.push(h('p', {}, h('a', { href: now.url, target: '_blank', rel: 'noopener noreferrer' }, known?.title || now.url), known?.author ? h('span', { className: 'quiet' }, ` by ${known.author}`) : ''));
      if (known?.problem) parts.push(h('p', { className: 'warn' }, known.problem));
      const way = (embed, text, hint) =>
        h('label', {}, h('input', { type: 'radio', name: 'web_video', checked: now.embed === embed, disabled: !editable || (embed && !canEmbed), onchange: () => { change('web_video', { ...now, embed }); drawWeb(); } }), text, h('span', { className: 'quiet' }, hint));
      parts.push(h('fieldset', { disabled: !editable }, h('legend', {}, 'How it opens'), h('div', { className: 'chips' }, way(true, 'Embed', ' plays inside the app'), way(false, 'Link', ' opens the website or its app'))));
      if (!known && !now.embed && editable) parts.push(button('Check if it can be embedded', () => look(now.url, false), 'link'));
      if (now.embed && known?.player) parts.push(h('iframe', { className: 'player', src: known.player, title: 'Preview of the video', allow: 'autoplay; encrypted-media; fullscreen; picture-in-picture' }));
      else if (now.embed && !known) parts.push(button('Show the preview', () => look(now.url, true), 'link'));
    }
    if (editable) {
      const input = h('input', { type: 'text', inputMode: 'url', maxLength: 500, placeholder: 'https://www.youtube.com/watch?v=…' });
      const add = button(now ? 'Replace it' : 'Add it', () => look(input.value.trim(), true));
      input.addEventListener('keydown', (e) => e.key === 'Enter' && add.click());
      parts.push(
        h('label', { className: 'field' }, now ? 'Use another address' : 'Address of the video', h('span', { className: 'hint' }, 'YouTube and TikTok can play inside the app. Any other website opens as a link.'), input),
        problem ? h('span', { className: 'problem', role: 'alert' }, problem) : '',
        h('div', { className: 'row' }, add, now && button('Take it off', async () => { found = null; change('web_video', null); drawWeb(); }, 'link')),
      );
    }
    webCard.replaceChildren(...parts);
  }

  /** Asks the server about [url], and puts it in the draft. */
  async function look(url, embed) {
    if (!url) return drawWeb('Paste the address of a video first.');
    let answer;
    try {
      answer = await api('/web-video', 'POST', { url });
    } catch (e) {
      return drawWeb(e.message);
    }
    found = answer;
    const next = { url: found.url, embed: embed && found.can_embed };
    if (data.web_video?.url !== next.url || data.web_video.embed !== next.embed) change('web_video', next);
    drawWeb();
  }

  async function upload(file) {
    if (file.size > MAX_BYTES) return notice('This video is larger than 500 MB.');
    if (file.size === 0) return notice('This file is empty.');
    const job = { stopped: false, label: h('p', { role: 'status' }, 'Starting…'), bar: h('progress', { max: 1, value: 0 }) };
    uploading = job;
    drawVideo();
    const key = `upload:${file.name}:${file.size}:${file.lastModified}`;
    try {
      let video = localStorage.getItem(key);
      let received = 0;
      if (video) {
        const known = await api(`/videos/${video}`).catch(() => null);
        if (known?.status === 'uploading') received = known.received;
        else video = null;
      }
      if (!video) {
        video = (await api('/videos', 'POST', { name: file.name, bytes: file.size })).id;
        localStorage.setItem(key, video);
      }
      let failures = 0;
      while (received < file.size && !job.stopped) {
        try {
          received = (await api(`/videos/${video}/data?offset=${received}`, 'PUT', file.slice(received, received + CHUNK), true)).received;
          failures = 0;
        } catch (e) {
          if (e.status && e.status !== 409 && e.status < 500) throw e;
          if (++failures > 8) throw new Error('The connection keeps breaking. Choose the same file later to go on.');
          job.label.textContent = 'Connection lost. Trying again…';
          await new Promise((r) => setTimeout(r, Math.min(1000 * 2 ** failures, 30000)));
          const now = await api(`/videos/${video}`).catch(() => null);
          if (now) received = now.status === 'uploading' ? now.received : file.size;
          continue;
        }
        job.bar.value = received / file.size;
        job.label.textContent = `Uploading, ${Math.floor((received / file.size) * 100)}%`;
      }
      if (job.stopped) return;
      job.label.textContent = 'Making a version for phones…';
      job.bar.removeAttribute('value');
      for (;;) {
        const now = await api(`/videos/${video}`).catch((e) => { if (e.status) throw e; return null; });
        if (job.stopped) return;
        if (now?.status === 'ready') break;
        if (now?.status === 'failed') throw new Error(now.problem);
        await new Promise((r) => setTimeout(r, 1500));
      }
      localStorage.removeItem(key);
      uploading = null;
      data.video = video;
      await save();
      notice('The video is in the draft.');
    } catch (e) {
      notice(e.message);
    } finally {
      if (uploading === job) uploading = null;
      if (!job.stopped) drawVideo();
    }
  }

  function drawAll() {
    drawForm();
    drawPhone();
    drawActions();
    drawHistory();
    if (!recipe) {
      drawVideo();
      drawWeb();
    }
  }

  layout(
    h('div', { className: 'row' }, h('h1', { className: 'grow' }, data.name || id), state.live ? !recipe && h('span', { className: 'quiet' }, `${KINDS[data.kind]}, ${SLOTS[data.kind][data.slot]}`) : h('span', { className: 'tag draft' }, 'New')),
    h('div', { className: 'editor' }, h('div', { className: 'form' }, !recipe && videoCard, !recipe && webCard, form), h('div', { className: 'side' }, actions, phone, history)),
  );
  drawAll();
}

// People --------------------------------------------------------------------

async function showPeople() {
  let { people } = await api('/people');
  const email = h('input', { type: 'email', required: true });
  const role = h('select', {}, ...['editor', 'reviewer', 'owner'].map((value) => h('option', { value }, ROLES[value])));
  const body = h('tbody');
  const draw = () =>
    body.replaceChildren(
      ...people.map((p) =>
        h(
          'tr',
          {},
          h('td', {}, p.email),
          h('td', {}, ROLES[p.role]),
          h('td', {}, !p.fixed && p.email !== me.email && button('Remove', async () => {
            if (!confirm(`Remove ${p.email}?`)) return;
            ({ people } = await api('/people', 'POST', { email: p.email, role: null }));
            draw();
          }, 'link')),
        ),
      ),
    );
  draw();
  layout(
    h('h1', {}, 'People'),
    h('div', { className: 'card scroll' }, h('table', {}, body)),
    h(
      'div',
      { className: 'card' },
      h('h2', {}, 'Add someone'),
      askForm('Email', email, 'Add', async (address) => {
        ({ people } = await api('/people', 'POST', { email: address, role: role.value }));
        email.value = '';
        draw();
      }, h('label', { className: 'field' }, 'Role', role)),
      h('p', { className: 'quiet' }, 'They sign in on this page with this address. Nobody here can see people’s health data.'),
    ),
  );
}

(async () => {
  try {
    settings = await request('settings.json');
    await open();
  } catch (e) {
    screen(h('p', {}, e.message), button('Try again', async () => location.reload(), 'main'));
  }
})();
