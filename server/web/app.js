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
const YES_NO = { yes: 'Yes', no: 'No' };
const ROLES = { owner: 'Owner: everything', editor: 'Editor: add and change drafts', reviewer: 'Reviewer: confirm safety answers' };
const FIELD_NAMES = { id: 'Name', name: 'Name', kind: 'Type', slot: 'Job', level: 'Level', cues: 'Instructions', seconds: 'Seconds', muscles: 'Muscles', load: 'Weight', each_side: 'Sides', pregnancy_safe: 'Pregnancy', gentle: 'Gentle', strains: 'Body areas', gear: 'Equipment', max_reps: 'Most reps', easier: 'Easier version', focus: 'Yoga focus', video: 'Video', check: 'Safety' };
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
    ...rest,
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
    if (page === 'exercise' && id) await showEditor(decodeURIComponent(id));
    else if (page === 'new') showNew();
    else if (page === 'people' && can.publish()) await showPeople();
    else await showLibrary();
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
      h('a', { href: '#library' }, 'Exercises'),
      can.publish() && h('a', { href: '#people' }, 'People'),
      h('span', { className: 'quiet' }, me.email),
      signOutButton(),
    ),
    h('main', {}, ...children),
  );
}

const filters = { text: '', kind: '', state: '' };
const STATES = {
  '': ['All', () => true],
  video: ['No video yet', (e) => e.live && !e.video && !e.hidden],
  draft: ['Drafts', (e) => e.draft],
  check: ['Not checked by a trainer', (e) => !e.checked && !e.hidden],
  hidden: ['Hidden', (e) => e.hidden],
};

async function showLibrary() {
  const { exercises } = await api('/exercises');
  const body = h('tbody');
  const count = h('p', { className: 'quiet', role: 'status' });
  const draw = () => {
    const words = filters.text.toLowerCase();
    const shown = exercises.filter((e) => e.name.toLowerCase().includes(words) && (!filters.kind || e.kind === filters.kind) && STATES[filters.state][1](e));
    count.textContent = `${shown.length} of ${exercises.length} exercises. ${exercises.filter((e) => e.video).length} have a video.`;
    body.replaceChildren(
      ...shown.map((e) =>
        h(
          'tr',
          {},
          h('td', {}, h('a', { href: `#exercise/${encodeURIComponent(e.id)}` }, e.name)),
          h('td', {}, KINDS[e.kind] || ''),
          h('td', {}, LEVELS[e.level] || ''),
          h('td', {}, e.video ? 'Yes' : h('span', { className: 'quiet' }, 'No')),
          h('td', {}, h('span', { className: 'row' }, e.hidden ? h('span', { className: 'tag' }, 'Hidden') : e.live && h('span', { className: 'tag live' }, 'Published'), e.draft && h('span', { className: 'tag draft' }, 'Draft'))),
        ),
      ),
    );
  };
  const pick = (name, options, label) =>
    h('select', { 'aria-label': label, value: filters[name], onchange: (e) => ((filters[name] = e.target.value), draw()) }, ...options.map(([value, text]) => h('option', { value, selected: value === filters[name] }, text)));
  layout(
    h('div', { className: 'row' }, h('h1', { className: 'grow' }, 'Exercises'), can.edit() && h('button', { className: 'main', type: 'button', onclick: () => (location.hash = 'new') }, 'Add an exercise')),
    h(
      'div',
      { className: 'card' },
      h(
        'div',
        { className: 'two' },
        h('input', { type: 'search', placeholder: 'Search by name', 'aria-label': 'Search by name', value: filters.text, oninput: (e) => ((filters.text = e.target.value), draw()) }),
        pick('kind', [['', 'All types'], ...Object.entries(KINDS)], 'Type'),
        pick('state', Object.entries(STATES).map(([k, v]) => [k, v[0]]), 'Show'),
      ),
      count,
      h('div', { className: 'scroll' }, h('table', {}, h('thead', {}, h('tr', {}, ...['Name', 'Type', 'Level', 'Video', 'Status'].map((t) => h('th', { scope: 'col' }, t)))), body)),
    ),
  );
  draw();
}

function showNew() {
  const name = h('input', { type: 'text', required: true, maxLength: 60 });
  const kind = h('select', {}, ...Object.entries(KINDS).map(([value, text]) => h('option', { value }, text)));
  layout(
    h(
      'div',
      { className: 'card' },
      h('h1', {}, 'Add an exercise'),
      askForm(
        'Name',
        name,
        'Continue',
        async (text) => {
          const id = text.toLowerCase().normalize('NFKD').replace(/[^a-z0-9]+/g, '-').replace(/^-+|-+$/g, '').slice(0, 60).replace(/-+$/, '');
          if (!id) throw new Error('Use letters or numbers in the name.');
          const { exercises } = await api('/exercises');
          if (exercises.some((e) => e.id === id)) throw new Error('There is already an exercise with this name.');
          const type = kind.value;
          await api(`/exercises/${id}/draft`, 'PUT', {
            data: { id, name: text, kind: type, slot: Object.keys(SLOTS[type])[0], level: 1, muscles: [], strains: [], gear: [], load: 'none', seconds: type === 'strength' ? null : 40, max_reps: null, each_side: false, cues: [], easier: null, focus: [], pregnancy_safe: null, gentle: null, picture: null, video: null },
          });
          location.hash = `exercise/${id}`;
        },
        h('label', { className: 'field' }, 'Type', kind),
      ),
    ),
  );
}

// Editor --------------------------------------------------------------------

async function showEditor(id) {
  let state = await api(`/exercises/${encodeURIComponent(id)}`);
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
              onchange: (e) => change(name, one ? (write ? write(value) : value) : e.target.checked ? [...data[name], value] : data[name].filter((v) => v !== value)),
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

  function drawForm() {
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
    phone.replaceChildren(
      data.video ? h('video', { src: `/v1/media/${data.video}.mp4`, muted: true, loop: true, autoplay: true, playsInline: true, controls: true }) : h('div', { className: 'empty' }, 'No video yet'),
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
  const path = `/exercises/${encodeURIComponent(id)}`;
  const save = async () => take(await api(`${path}/draft`, 'PUT', { data }));

  function drawActions() {
    const open = state.problems.filter((p) => p.field !== 'check');
    const parts = [h('h2', {}, 'Publish')];
    if (dirty) parts.push(h('p', {}, 'You have changes that are not saved.'));
    else if (!state.draft) parts.push(h('p', {}, state.hidden ? 'Hidden. New plans do not use it.' : 'This is what people see now.'));
    else if (open.length) parts.push(h('p', { className: 'warn' }, `To finish: ${open.map((p) => `${FIELD_NAMES[p.field] || p.field} ${p.problem}`).join('. ')}.`));
    if (editable) parts.push(Object.assign(button('Save draft', async () => { await save(); notice('Draft saved. People do not see it yet.'); }, dirty ? 'main' : ''), { disabled: !dirty }));

    if (!dirty && state.needs_check && !open.length) {
      if (state.checked_name) parts.push(h('p', {}, `Safety confirmed by ${state.checked_name}.`));
      else if (can.check()) {
        const name = h('input', { type: 'text', maxLength: 80, required: true });
        parts.push(
          askForm('Trainer’s full name', name, 'Confirm the safety answers', async (text) => take(await api(`${path}/check`, 'POST', { name: text }))),
          h('p', { className: 'quiet' }, 'Only confirm if a qualified trainer has looked at the safety answers.'),
        );
      } else parts.push(h('p', { className: 'warn' }, 'A trainer must confirm the safety answers.'));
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
          else location.hash = 'library';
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
          notice(next.hidden ? 'Hidden. Past workouts still show its name.' : 'New plans can use it again.');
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
    drawVideo();
  }

  layout(
    h('div', { className: 'row' }, h('h1', { className: 'grow' }, data.name || id), state.live ? h('span', { className: 'quiet' }, `${KINDS[data.kind]}, ${SLOTS[data.kind][data.slot]}`) : h('span', { className: 'tag draft' }, 'New')),
    h('div', { className: 'editor' }, h('div', { className: 'form' }, videoCard, form), h('div', { className: 'side' }, actions, phone, history)),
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
