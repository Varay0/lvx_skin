const isNUI = typeof GetParentResourceName === "function";
const resourceName = isNUI ? GetParentResourceName() : "lvx_skin";

const root = document.getElementById("app");
const categoryListEl = document.getElementById("category-list");
const slidersContainerEl = document.getElementById("sliders-container");
const wardrobePanelEl = document.getElementById("wardrobe-panel");
const wardrobeListEl = document.getElementById("wardrobe-list");
const titleEl = document.getElementById("skin-title");
const confirmPriceEl = document.getElementById("confirm-price");
const savePriceEl = document.getElementById("save-price");
const btnReset = document.getElementById("btn-reset");
const btnConfirm = document.getElementById("btn-confirm");
const btnSaveOutfit = document.getElementById("btn-save-outfit");
const outfitNameInput = document.getElementById("outfit-name");

let state = {
  open: false,
  mode: "skin",
  freeMode: true,
  confirmPrice: 0,
  savePrice: 0,
  wardrobe: [],
  currentCategory: "body",
  limits: {}
};

// ===== Face Presets =====
const FACE_PRESETS = [
  { id: 0, name: "Preset 01", mom: 21, dad: 0,  faceW: 0.55, skinW: 0.40, eye: 2 },
  { id: 1, name: "Preset 02", mom: 15, dad: 4,  faceW: 0.30, skinW: 0.70, eye: 5 },
  { id: 2, name: "Preset 03", mom: 10, dad: 10, faceW: 0.50, skinW: 0.50, eye: 0 },
  { id: 3, name: "Preset 04", mom: 5,  dad: 12, faceW: 0.70, skinW: 0.20, eye: 9 },
  { id: 4, name: "Preset 05", mom: 30, dad: 2,  faceW: 0.40, skinW: 0.40, eye: 3 },
];

const SKIN_CATEGORIES = [
  {
    id: "skin",
    iconClass: "category-icon category-icon-skin",
    sliders: [
      { id: "face_preset", label: "ใบหน้า (Preset)", min: 0, max: FACE_PRESETS.length - 1, step: 1 },
      { id: "skin_md_weight", label: "โทนสีผิว", min: 0, max: 100, step: 1 },
      { id: "eye_color", label: "สีตา", min: 0, max: 32, step: 1 },
    ]
  },
  {
    id: "head",
    iconClass: "category-icon category-icon-head",
    sliders: [
      { id: "hair_1", label: "ทรงผม", min: 0, max: 80, step: 1 },
      { id: "hair_2", label: "สีผม", min: 0, max: 45, step: 1 },
      { id: "beard_1", label: "หนวด", min: 0, max: 28, step: 1 },
      { id: "beard_2", label: "ความเข้มหนวด", min: 0, max: 10, step: 1 },
      { id: "eyebrows_1", label: "คิ้ว", min: 0, max: 33, step: 1 },
      { id: "eyebrows_2", label: "ความเข้มคิ้ว", min: 0, max: 10, step: 1 },
    ]
  },
  {
    id: "body",
    iconClass: "category-icon category-icon-body",
    sliders: [
      { id: "tshirt_1", label: "เสื้อใน", min: 0, max: 200, step: 1 },
      { id: "tshirt_2", label: "สีเสื้อใน", min: 0, max: 20, step: 1 },
      { id: "torso_1", label: "เสื้อ", min: 0, max: 200, step: 1 },
      { id: "torso_2", label: "สีเสื้อ", min: 0, max: 20, step: 1 },
      { id: "arms", label: "แขน/ถุงมือ", min: 0, max: 50, step: 1 },
    ]
  },
  {
    id: "legs",
    iconClass: "category-icon category-icon-legs",
    sliders: [
      { id: "pants_1", label: "กางเกง", min: 0, max: 100, step: 1 },
      { id: "pants_2", label: "สีกางเกง", min: 0, max: 20, step: 1 },
    ]
  },
  {
    id: "feet",
    iconClass: "category-icon category-icon-feet",
    sliders: [
      { id: "shoes_1", label: "รองเท้า", min: 0, max: 100, step: 1 },
      { id: "shoes_2", label: "สีรองเท้า", min: 0, max: 20, step: 1 },
    ]
  }
];

const CLOTHES_CATEGORIES = SKIN_CATEGORIES.filter(c => c.id !== "skin");
function getCategoriesByMode(mode){
  return mode === "skin" ? SKIN_CATEGORIES : CLOTHES_CATEGORIES;
}

function postNUI(action, data = {}) {
  if (!isNUI) {
    console.log("[DEV] POST", action, data);
    return;
  }
  fetch(`https://${resourceName}/${action}`, {
    method: "POST",
    headers: { "Content-Type": "application/json; charset=UTF-8" },
    body: JSON.stringify(data)
  }).catch(() => {});
}

function renderCategories() {
  const list = getCategoriesByMode(state.mode);
  categoryListEl.innerHTML = "";
  list.forEach(cat => {
    const btn = document.createElement("button");
    btn.className = "category-btn";
    if (cat.id === state.currentCategory) btn.classList.add("active");
    const icon = document.createElement("span");
    icon.className = cat.iconClass;
    btn.appendChild(icon);
    btn.addEventListener("click", () => {
      state.currentCategory = cat.id;
      renderCategories();
      renderSliders();
      postNUI("changeCategory", { category: cat.id });
    });
    categoryListEl.appendChild(btn);
  });
}

function createSliderRow(sl) {
  const row = document.createElement("div");
  row.className = "slider-row";

  const label = document.createElement("div");
  label.className = "slider-label";
  label.textContent = sl.label;
  row.appendChild(label);

  const controls = document.createElement("div");
  controls.className = "slider-controls";

  const range = document.createElement("input");
  range.type = "range";
  range.className = "slider-input";
  range.min = sl.min;
  range.max = sl.max;
  range.step = sl.step;
  range.value = sl.min;
  range.dataset.sliderId = sl.id;

  const stepGroup = document.createElement("div");
  stepGroup.className = "slider-step-group";

  const btnMinus = document.createElement("button");
  btnMinus.className = "slider-step-btn";
  btnMinus.textContent = "<";

  const valueSpan = document.createElement("span");
  valueSpan.className = "slider-value";
  valueSpan.textContent = range.value;

  const btnPlus = document.createElement("button");
  btnPlus.className = "slider-step-btn";
  btnPlus.textContent = ">";

  const onChange = (v) => {
    const valNum = Number(v);
    valueSpan.textContent = valNum;

    if (sl.id === "face_preset"){
      const p = FACE_PRESETS[valNum];
      if (p) postNUI("selectPreset", p);
      return;
    }

    postNUI("updateSlider", { sliderId: sl.id, value: valNum });
  };

  range.addEventListener("input", e => onChange(e.target.value));

  btnMinus.addEventListener("click", () => {
    const cur = Number(range.value);
    const next = Math.max(sl.min, cur - sl.step);
    range.value = next;
    onChange(next);
  });

  btnPlus.addEventListener("click", () => {
    const cur = Number(range.value);
    const next = Math.min(sl.max, cur + sl.step);
    range.value = next;
    onChange(next);
  });

  stepGroup.appendChild(btnMinus);
  stepGroup.appendChild(valueSpan);
  stepGroup.appendChild(btnPlus);

  controls.appendChild(range);
  controls.appendChild(stepGroup);
  row.appendChild(controls);

  return row;
}

function renderSliders(){
  const list = getCategoriesByMode(state.mode);
  const cat = list.find(c => c.id === state.currentCategory) || list[0];
  if (!cat){ slidersContainerEl.innerHTML = ""; return; }

  slidersContainerEl.innerHTML = "";

  cat.sliders.forEach(sl => {
    const lim = state.limits?.[sl.id];
    if (lim && sl.id.endsWith("_1")) sl.max = lim.drawable;

    if (sl.id.endsWith("_2")) {
      const pairId = sl.id.replace("_2","_1");
      const selectedDrawable =
        Number(document.querySelector(`input[data-slider-id="${pairId}"]`)?.value || 0);
      const pairLim = state.limits?.[pairId];
      if (pairLim && pairLim.textures && pairLim.textures[selectedDrawable] !== undefined) {
        sl.max = pairLim.textures[selectedDrawable];
      }
    }

    slidersContainerEl.appendChild(createSliderRow(sl));
  });
}

function renderWardrobe(){
  wardrobeListEl.innerHTML = "";
  if (!state.wardrobe?.length) return;
  state.wardrobe.forEach(item => {
    const row = document.createElement("div");
    row.className = "wardrobe-item";
    const nameSpan = document.createElement("span");
    nameSpan.className = "wardrobe-item-name";
    nameSpan.textContent = item.name || `Outfit #${item.id}`;
    const btnUse = document.createElement("button");
    btnUse.className = "btn-wardrobe-use";
    btnUse.textContent = "เรียกใช้";
    btnUse.addEventListener("click", () => postNUI("useOutfit", { id: item.id }));
    row.appendChild(nameSpan);
    row.appendChild(btnUse);
    wardrobeListEl.appendChild(row);
  });
}

function openUI(payload){
  state.open = true;
  state.mode = payload.mode || "skin";
  state.freeMode = !!payload.freeMode;
  state.confirmPrice = payload.confirmPrice || 0;
  state.savePrice = payload.savePrice || 0;
  state.wardrobe = payload.wardrobe || [];
  state.limits = payload.limits || {};
  state.currentCategory = (state.mode === "skin") ? "skin" : "body";

  titleEl.textContent = (state.mode === "skin") ? "SKIN MENU" : "CLOTHES SHOP";
  confirmPriceEl.textContent = `${state.confirmPrice}$`;
  savePriceEl.textContent = `${state.savePrice}$`;

  if (state.mode === "skin" || state.freeMode){
    wardrobePanelEl.classList.add("hidden");
  } else {
    wardrobePanelEl.classList.remove("hidden");
  }

  root.classList.remove("hidden");
  renderCategories();
  renderSliders();
  renderWardrobe();
}

function closeUI(){ state.open = false; root.classList.add("hidden"); }

window.addEventListener("message", (e) => {
  const { action, payload } = e.data || {};
  if (action === "open") openUI(payload || {});
  if (action === "close") closeUI();
  if (action === "updateWardrobe"){ state.wardrobe = payload || []; renderWardrobe(); }
});

btnReset.addEventListener("click", () => postNUI("reset"));
btnConfirm.addEventListener("click", () => postNUI("confirm"));
btnSaveOutfit.addEventListener("click", () => {
  const name = (outfitNameInput.value || "").trim();
  if (!name){
    outfitNameInput.classList.add("shake");
    setTimeout(()=> outfitNameInput.classList.remove("shake"), 300);
    return;
  }
  postNUI("saveOutfit", { name });
});

window.addEventListener("keydown", (e) => {
  if (!state.open) return;
  if (e.key === "Backspace"){
    e.preventDefault();
    postNUI("close");
  }
});

if (!isNUI){
  document.body.classList.add("dev-preview");
  openUI({ mode:"skin", freeMode:true, confirmPrice:0, savePrice:1000, wardrobe:[], limits:{} });
}
