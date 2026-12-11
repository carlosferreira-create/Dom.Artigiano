/* ==========================================================================
   DOM ARTIGIANO — interactions
   ========================================================================== */

(() => {
  'use strict';

  const html = document.documentElement;
  const body = document.body;
  const reducedMotionQuery = window.matchMedia('(prefers-reduced-motion: reduce)');
  let reducedMotion = reducedMotionQuery.matches;

  reducedMotionQuery.addEventListener?.('change', (event) => {
    reducedMotion = event.matches;
  });

  /* ------------------------------------------------------------------------
     Page ready — hero entrance
     ------------------------------------------------------------------------ */

  const markReady = () => body.classList.add('is-ready');
  if (document.readyState === 'complete') {
    window.requestAnimationFrame(markReady);
  } else {
    window.addEventListener('load', () => window.requestAnimationFrame(markReady), { once: true });
    window.setTimeout(markReady, 1200);
  }

  /* ------------------------------------------------------------------------
     Header + mobile menu
     ------------------------------------------------------------------------ */

  const header = document.getElementById('site-header');
  const menu = document.getElementById('mobile-menu');
  const menuToggle = document.querySelector('.menu-toggle');
  const menuLabel = menuToggle?.querySelector('.menu-toggle__label');
  let menuOpen = false;
  let lastMenuTrigger = null;

  const updateHeader = () => {
    if (!header) return;
    header.classList.toggle('is-scrolled', window.scrollY > 28);
  };

  const setMenu = (open) => {
    if (!menu || !menuToggle) return;
    menuOpen = open;
    menu.classList.toggle('is-open', open);
    header?.classList.toggle('menu-open', open);
    body.classList.toggle('menu-open', open);
    menuToggle.setAttribute('aria-expanded', String(open));
    menuToggle.setAttribute('aria-label', open ? 'Fechar menu' : 'Abrir menu');
    menu.setAttribute('aria-hidden', String(!open));
    if (menuLabel) menuLabel.textContent = open ? 'Fechar' : 'Menu';

    if (open) {
      lastMenuTrigger = document.activeElement;
      const firstLink = menu.querySelector('a');
      window.setTimeout(() => firstLink?.focus(), 160);
    } else if (lastMenuTrigger instanceof HTMLElement) {
      lastMenuTrigger.focus();
      lastMenuTrigger = null;
    }
  };

  menuToggle?.addEventListener('click', () => setMenu(!menuOpen));
  menu?.querySelectorAll('a').forEach((link) => {
    link.addEventListener('click', () => setMenu(false));
  });

  document.addEventListener('keydown', (event) => {
    if (event.key === 'Escape' && menuOpen) {
      setMenu(false);
      menuToggle?.focus();
    }
  });

  updateHeader();

  /* ------------------------------------------------------------------------
     Smooth anchor navigation
     ------------------------------------------------------------------------ */

  document.querySelectorAll('a[href^="#"]').forEach((link) => {
    link.addEventListener('click', (event) => {
      const targetId = link.getAttribute('href');
      if (!targetId || targetId === '#') return;
      const target = document.querySelector(targetId);
      if (!target) return;

      event.preventDefault();
      if (menuOpen) setMenu(false);

      window.setTimeout(() => {
        target.scrollIntoView({
          behavior: reducedMotion ? 'auto' : 'smooth',
          block: 'start'
        });
        if (history.replaceState) history.replaceState(null, '', targetId);
      }, menuOpen ? 80 : 0);
    });
  });

  /* ------------------------------------------------------------------------
     Reveal on scroll + stagger
     ------------------------------------------------------------------------ */

  const revealGroups = document.querySelectorAll(
    '.section-head, .tradition-copy, .material-copy, .process-step, .custom-intro, .option-row, .exotic-grid, .masonry, .contact-copy, .contact-details, .footer-grid'
  );

  revealGroups.forEach((group) => {
    const members = Array.from(group.children).filter((child) =>
      child.classList.contains('reveal') || child.classList.contains('reveal--mask')
    );
    const step = group.classList.contains('exotic-grid') ? 0.08 : 0.1;
    members.forEach((member, index) => {
      member.style.setProperty('--reveal-delay', `${Math.min(index, 7) * step}s`);
    });
  });

  const revealElements = document.querySelectorAll('.reveal, .reveal--mask');
  const revealObserver = new IntersectionObserver(
    (entries, observer) => {
      entries.forEach((entry) => {
        if (!entry.isIntersecting) return;
        entry.target.classList.add('is-visible');
        observer.unobserve(entry.target);
      });
    },
    {
      threshold: 0.12,
      rootMargin: '0px 0px -7% 0px'
    }
  );

  revealElements.forEach((element) => revealObserver.observe(element));

  /* ------------------------------------------------------------------------
     Scroll-driven details: header, process line
     ------------------------------------------------------------------------ */

  const processTimeline = document.getElementById('process-timeline');
  const processSteps = processTimeline
    ? Array.from(processTimeline.querySelectorAll('.process-step'))
    : [];
  const timelineProgress = document.getElementById('timeline-progress');

  const updateProcess = () => {
    if (!processTimeline || processSteps.length === 0 || !timelineProgress) return;

    const marker = window.innerHeight * 0.48;
    let activeIndex = 0;

    processSteps.forEach((step, index) => {
      const rect = step.getBoundingClientRect();
      if (rect.top < marker) activeIndex = index;
    });

    const timelineRect = processTimeline.getBoundingClientRect();
    const activeRect = processSteps[activeIndex].getBoundingClientRect();
    const markerPosition = activeRect.top - timelineRect.top + 22;
    const maxHeight = Math.max(0, timelineRect.height - 16);
    timelineProgress.style.height = `${Math.max(0, Math.min(markerPosition, maxHeight))}px`;
  };

  let scrollTicking = false;

  const onScroll = () => {
    if (scrollTicking) return;
    scrollTicking = true;
    window.requestAnimationFrame(() => {
      updateHeader();
      updateProcess();
      updateModelControls();
      scrollTicking = false;
    });
  };

  window.addEventListener('scroll', onScroll, { passive: true });
  window.addEventListener('resize', onScroll);
  updateProcess();

  /* ------------------------------------------------------------------------
     Measurement modal
     ------------------------------------------------------------------------ */

  const modal = document.getElementById('measure-modal');
  const modalClose = document.getElementById('measure-close');
  const modalScroll = document.getElementById('measure-scroll');
  const modalProgress = document.getElementById('measure-progress-bar');
  const modalSubmit = document.getElementById('measure-submit');
  const modalOpeners = document.querySelectorAll('[data-open-modal]');
  let modalTrigger = null;

  const updateModalProgress = () => {
    if (!modalScroll || !modalProgress) return;
    const maxScroll = modalScroll.scrollHeight - modalScroll.clientHeight;
    const progress = maxScroll > 0 ? modalScroll.scrollTop / maxScroll : 0;
    modalProgress.style.width = `${Math.min(100, Math.max(0, progress * 100))}%`;
  };

  const openModal = () => {
    if (!modal || typeof modal.showModal !== 'function') return;
    modalTrigger = document.activeElement;
    modal.showModal();
    body.classList.add('modal-open');
    if (modalScroll) modalScroll.scrollTop = 0;
    updateModalProgress();
    window.setTimeout(() => modalClose?.focus(), 80);
  };

  const closeModal = () => {
    if (!modal || !modal.open) return;
    modal.close();
  };

  modalOpeners.forEach((button) => button.addEventListener('click', openModal));
  modalClose?.addEventListener('click', closeModal);
  modalSubmit?.addEventListener('click', () => {
    closeModal();
    window.setTimeout(() => {
      document.getElementById('contato')?.scrollIntoView({
        behavior: reducedMotion ? 'auto' : 'smooth',
        block: 'start'
      });
    }, 180);
  });

  modal?.addEventListener('click', (event) => {
    if (event.target === modal) closeModal();
  });

  modal?.addEventListener('close', () => {
    body.classList.remove('modal-open');
    if (modalTrigger instanceof HTMLElement) modalTrigger.focus();
    modalTrigger = null;
  });

  modalScroll?.addEventListener('scroll', updateModalProgress, { passive: true });

  const modalRevealObserver = new IntersectionObserver(
    (entries, observer) => {
      entries.forEach((entry) => {
        if (!entry.isIntersecting) return;
        entry.target.classList.add('is-visible');
        observer.unobserve(entry.target);
      });
    },
    {
      root: modalScroll,
      threshold: 0.1,
      rootMargin: '0px 0px -6% 0px'
    }
  );

  document.querySelectorAll('.measure-reveal').forEach((element) => modalRevealObserver.observe(element));

  /* ------------------------------------------------------------------------
     Models carousel
     ------------------------------------------------------------------------ */

  const modelTrack = document.getElementById('model-track');
  const modelPrev = document.getElementById('model-prev');
  const modelNext = document.getElementById('model-next');
  const modelCards = modelTrack ? Array.from(modelTrack.querySelectorAll('.model-card')) : [];

  function getModelStep() {
    if (!modelTrack || modelCards.length === 0) return 0;
    const styles = window.getComputedStyle(modelTrack);
    const gap = parseFloat(styles.columnGap || styles.gap || '0') || 0;
    return modelCards[0].getBoundingClientRect().width + gap;
  }

  function updateModelControls() {
    if (!modelTrack || modelCards.length === 0) return;
    const maxScroll = modelTrack.scrollWidth - modelTrack.clientWidth;

    if (modelPrev) modelPrev.disabled = modelTrack.scrollLeft <= 4;
    if (modelNext) modelNext.disabled = modelTrack.scrollLeft >= maxScroll - 4;
  }

  modelPrev?.addEventListener('click', () => {
    modelTrack?.scrollBy({
      left: -getModelStep(),
      behavior: reducedMotion ? 'auto' : 'smooth'
    });
  });

  modelNext?.addEventListener('click', () => {
    modelTrack?.scrollBy({
      left: getModelStep(),
      behavior: reducedMotion ? 'auto' : 'smooth'
    });
  });

  modelTrack?.addEventListener('scroll', updateModelControls, { passive: true });
  updateModelControls();

  // Desktop drag with a light inertia
  if (modelTrack) {
    let dragging = false;
    let startX = 0;
    let startScrollLeft = 0;
    let lastX = 0;
    let lastTime = 0;
    let velocity = 0;
    let glideFrame = 0;

    const cancelGlide = () => {
      if (glideFrame) window.cancelAnimationFrame(glideFrame);
      glideFrame = 0;
    };

    modelTrack.addEventListener('pointerdown', (event) => {
      if (event.pointerType === 'touch' || event.button !== 0) return;
      cancelGlide();
      dragging = true;
      startX = event.clientX;
      startScrollLeft = modelTrack.scrollLeft;
      lastX = event.clientX;
      lastTime = performance.now();
      velocity = 0;
      modelTrack.classList.add('is-dragging');
      modelTrack.setPointerCapture?.(event.pointerId);
    });

    modelTrack.addEventListener('pointermove', (event) => {
      if (!dragging) return;
      const delta = event.clientX - startX;
      modelTrack.scrollLeft = startScrollLeft - delta;

      const now = performance.now();
      const deltaTime = Math.max(1, now - lastTime);
      velocity = (event.clientX - lastX) / deltaTime;
      lastX = event.clientX;
      lastTime = now;
    });

    const endDrag = () => {
      if (!dragging) return;
      dragging = false;
      modelTrack.classList.remove('is-dragging');

      const glide = () => {
        if (Math.abs(velocity) < 0.015) {
          glideFrame = 0;
          return;
        }
        modelTrack.scrollLeft -= velocity * 18;
        velocity *= 0.93;
        glideFrame = window.requestAnimationFrame(glide);
      };

      glideFrame = window.requestAnimationFrame(glide);
    };

    modelTrack.addEventListener('pointerup', endDrag);
    modelTrack.addEventListener('pointercancel', endDrag);
    modelTrack.addEventListener('pointerleave', (event) => {
      if (event.buttons === 0) endDrag();
    });
  }

  /* ------------------------------------------------------------------------
     Leather selector
     ------------------------------------------------------------------------ */

  const leatherData = {
    nobuck: {
      name: 'Nobuck',
      description:
        'Toque aveludado e aspecto fosco. Sofisticado e acolhedor, ideal para visuais mais descontraídos.',
      features: ['Aveludado', 'Fosco', 'Macio ao toque'],
      img: 'assets/img/couro-nobuck-base.jpg',
      layer: 'IMG 22 - couro-nobuck-base',
      colors: [
        { name: 'Preto', hex: '#1A1A1A', opacity: 0.9, dark: true },
        { name: 'Royal', hex: '#2A4A9C', opacity: 0.84 },
        { name: 'Stone', hex: '#B8AFA2', opacity: 0.82 },
        { name: 'Brown', hex: '#5C3A21', opacity: 0.86 },
        { name: 'Burgundy', hex: '#5E1F2A', opacity: 0.86 },
        { name: 'Capuccino', hex: '#9C7A5B', opacity: 0.84 },
        { name: 'Azul Bebê', hex: '#A9C7E3', opacity: 0.78 },
        { name: 'Tangerina', hex: '#E3793A', opacity: 0.8 },
        { name: 'Verde Mint', hex: '#A8D5BA', opacity: 0.78 },
        { name: 'Verde Musgo', hex: '#5A6B3B', opacity: 0.86 }
      ]
    },
    floater: {
      name: 'Floater',
      description:
        'Grão naturalmente texturizado, encorpado e resistente. Disfarça marcas de uso e envelhece com elegância.',
      features: ['Granulado', 'Resistente', 'Versátil'],
      img: 'assets/img/couro-floater-base.jpg',
      layer: 'IMG 23 - couro-floater-base',
      colors: [
        { name: 'Preto', hex: '#1A1A1A', opacity: 0.9, dark: true },
        { name: 'Capuccino', hex: '#9C7A5B', opacity: 0.85 },
        { name: 'Marinho', hex: '#1F2A44', opacity: 0.88 },
        { name: 'Off-white', hex: '#EFEAE0', opacity: 0.72 },
        { name: 'Brown', hex: '#5C3A21', opacity: 0.86 },
        { name: 'Burgundy', hex: '#5E1F2A', opacity: 0.85 },
        { name: 'Vermelho', hex: '#A3242B', opacity: 0.84 },
        { name: 'Amarelo', hex: '#E0B43A', opacity: 0.78 },
        { name: 'Azul Bebê', hex: '#A9C7E3', opacity: 0.78 },
        { name: 'Verde Petróleo', hex: '#1F4E4F', opacity: 0.88 }
      ]
    },
    cromo: {
      name: 'Cromo Alemão',
      description:
        'Liso, firme e de brilho refinado. O clássico absoluto para sapatos sociais.',
      features: ['Liso', 'Brilho natural', 'Formal'],
      img: 'assets/img/couro-cromo-base.jpg',
      layer: 'IMG 24 - couro-cromo-base',
      colors: [
        { name: 'Preto', hex: '#1A1A1A', opacity: 0.9, dark: true },
        { name: 'New Brown', hex: '#6B4226', opacity: 0.87 },
        { name: 'Marinho', hex: '#1F2A44', opacity: 0.88 },
        { name: 'Burgundy', hex: '#5E1F2A', opacity: 0.86 },
        { name: 'Azul Bebê', hex: '#A9C7E3', opacity: 0.8 },
        { name: 'Verde Petróleo', hex: '#1F4E4F', opacity: 0.88 },
        { name: 'Oceano', hex: '#2B6F8E', opacity: 0.86 }
      ]
    }
  };

  const leatherPanel = document.getElementById('leather-panel');
  const leatherTabs = Array.from(document.querySelectorAll('.leather-tab'));
  const leatherTabLine = document.getElementById('leather-tab-line');
  const leatherName = document.getElementById('leather-name');
  const leatherDescription = document.getElementById('leather-description');
  const leatherFeatures = document.getElementById('leather-features');
  const leatherColorCount = document.getElementById('leather-color-count');
  const leatherSwatches = document.getElementById('leather-swatches');
  const leatherTexture = document.getElementById('leather-texture');
  const leatherViewer = document.getElementById('leather-viewer');
  const leatherTint = document.getElementById('leather-tint');
  const selectedColor = document.getElementById('selected-color');

  let activeLeather = 'nobuck';
  let activeColorIndex = 0;

  const updateTabLine = () => {
    const activeTab = leatherTabs.find((tab) => tab.dataset.leather === activeLeather);
    if (!activeTab || !leatherTabLine) return;
    leatherTabLine.style.width = `${activeTab.offsetWidth}px`;
    leatherTabLine.style.transform = `translateX(${activeTab.offsetLeft}px)`;
  };

  const updateLeatherTexture = () => {
    const data = leatherData[activeLeather];
    const color = data.colors[activeColorIndex];
    if (!data || !color) return;

    if (leatherTexture) {
      leatherTexture.src = data.img;
      leatherTexture.alt = `Textura de couro ${data.name} na cor ${color.name}.`;
      leatherTexture.dataset.layer = data.layer;
    }

    if (leatherTint) {
      leatherTint.style.backgroundColor = color.hex;
      leatherTint.style.opacity = String(color.opacity);
    }

    if (leatherViewer) {
      leatherViewer.classList.toggle('is-cromo', activeLeather === 'cromo');
      leatherViewer.classList.toggle('is-dark', Boolean(color.dark));
      leatherViewer.setAttribute(
        'aria-label',
        `Textura do couro ${data.name} na cor ${color.name}`
      );
    }

    if (selectedColor) selectedColor.textContent = color.name;

    leatherSwatches?.querySelectorAll('.swatch').forEach((swatch, index) => {
      const isActive = index === activeColorIndex;
      swatch.classList.toggle('is-active', isActive);
      swatch.setAttribute('aria-pressed', String(isActive));
    });
  };

  const buildSwatches = () => {
    const data = leatherData[activeLeather];
    if (!leatherSwatches || !data) return;
    leatherSwatches.innerHTML = data.colors
      .map(
        (color, index) => `
          <button
            class="swatch${index === activeColorIndex ? ' is-active' : ''}"
            type="button"
            data-color="${color.name}"
            data-index="${index}"
            style="--swatch: ${color.hex}"
            aria-label="${color.name}"
            aria-pressed="${index === activeColorIndex}"
          ></button>
        `
      )
      .join('');

    leatherSwatches.querySelectorAll('.swatch').forEach((swatch) => {
      swatch.addEventListener('click', () => {
        activeColorIndex = Number(swatch.dataset.index);
        updateLeatherTexture();
      });
    });
  };

  const setLeather = (key, animate = true) => {
    const data = leatherData[key];
    if (!data) return;

    activeLeather = key;
    activeColorIndex = 0;

    leatherTabs.forEach((tab) => {
      const isActive = tab.dataset.leather === key;
      tab.classList.toggle('is-active', isActive);
      tab.setAttribute('aria-selected', String(isActive));
      tab.tabIndex = isActive ? 0 : -1;
    });

    updateTabLine();

    const apply = () => {
      if (leatherName) leatherName.textContent = data.name;
      if (leatherDescription) leatherDescription.textContent = data.description;
      if (leatherColorCount) leatherColorCount.textContent = String(data.colors.length);
      if (leatherFeatures) {
        leatherFeatures.innerHTML = data.features.map((feature) => `<li>${feature}</li>`).join('');
        leatherFeatures.setAttribute('aria-label', `Características do couro ${data.name}`);
      }
      if (leatherSwatches) {
        leatherSwatches.setAttribute('aria-label', `Cores disponíveis para ${data.name}`);
      }
      if (leatherPanel) {
        leatherPanel.setAttribute('aria-labelledby', `tab-${key}`);
      }
      buildSwatches();
      updateLeatherTexture();
    };

    if (!animate || reducedMotion || !leatherPanel) {
      apply();
      return;
    }

    leatherPanel.classList.add('is-changing');
    window.setTimeout(() => {
      apply();
      window.requestAnimationFrame(() => leatherPanel.classList.remove('is-changing'));
    }, 190);
  };

  leatherTabs.forEach((tab, index) => {
    tab.addEventListener('click', () => setLeather(tab.dataset.leather));

    tab.addEventListener('keydown', (event) => {
      if (!['ArrowLeft', 'ArrowRight', 'Home', 'End'].includes(event.key)) return;
      event.preventDefault();
      let nextIndex = index;
      if (event.key === 'ArrowRight') nextIndex = (index + 1) % leatherTabs.length;
      if (event.key === 'ArrowLeft') nextIndex = (index - 1 + leatherTabs.length) % leatherTabs.length;
      if (event.key === 'Home') nextIndex = 0;
      if (event.key === 'End') nextIndex = leatherTabs.length - 1;
      leatherTabs[nextIndex].focus();
      setLeather(leatherTabs[nextIndex].dataset.leather);
    });
  });

  setLeather('nobuck', false);
  window.addEventListener('resize', () => {
    updateTabLine();
    updateModelControls();
  });
  document.fonts?.ready.then(updateTabLine);

  /* ------------------------------------------------------------------------
     Lightbox
     ------------------------------------------------------------------------ */

  const lightbox = document.getElementById('lightbox');
  const lightboxImage = document.getElementById('lightbox-img');
  const lightboxCaption = document.getElementById('lightbox-caption');
  const lightboxCount = document.getElementById('lightbox-count');
  const lightboxTint = document.getElementById('lightbox-tint');
  const lightboxSheen = document.getElementById('lightbox-sheen');
  const lightboxClose = document.getElementById('lightbox-close');
  const lightboxPrev = document.getElementById('lightbox-prev');
  const lightboxNext = document.getElementById('lightbox-next');

  let lightboxItems = [];
  let lightboxIndex = 0;
  let lightboxTrigger = null;

  const updateLightbox = () => {
    const item = lightboxItems[lightboxIndex];
    if (!item || !lightboxImage) return;

    lightboxImage.src = item.src;
    lightboxImage.alt = item.alt || item.caption || '';
    if (lightboxCaption) lightboxCaption.textContent = item.caption || '';
    if (lightboxCount) {
      lightboxCount.textContent = `${String(lightboxIndex + 1).padStart(2, '0')} / ${String(
        lightboxItems.length
      ).padStart(2, '0')}`;
    }

    if (lightboxTint) {
      lightboxTint.style.backgroundColor = item.tint || 'transparent';
      lightboxTint.style.opacity = item.tint ? String(item.tintOpacity ?? 0.9) : '0';
    }
    if (lightboxSheen) {
      lightboxSheen.style.opacity = item.sheen ? '1' : '0';
    }

    const multiple = lightboxItems.length > 1;
    if (lightboxPrev) lightboxPrev.style.display = multiple ? 'grid' : 'none';
    if (lightboxNext) lightboxNext.style.display = multiple ? 'grid' : 'none';
  };

  const openLightbox = (items, index = 0, trigger = null) => {
    if (!lightbox || !items.length) return;
    lightboxItems = items;
    lightboxIndex = index;
    lightboxTrigger = trigger || document.activeElement;
    updateLightbox();
    lightbox.hidden = false;
    body.classList.add('no-scroll');
    lightboxClose?.focus();
  };

  const closeLightbox = () => {
    if (!lightbox || lightbox.hidden) return;
    lightbox.hidden = true;
    body.classList.remove('no-scroll');
    if (lightboxTrigger instanceof HTMLElement) lightboxTrigger.focus();
    lightboxTrigger = null;
  };

  const stepLightbox = (direction) => {
    if (lightboxItems.length < 2) return;
    lightboxIndex = (lightboxIndex + direction + lightboxItems.length) % lightboxItems.length;
    updateLightbox();
  };

  lightboxClose?.addEventListener('click', closeLightbox);
  lightboxPrev?.addEventListener('click', () => stepLightbox(-1));
  lightboxNext?.addEventListener('click', () => stepLightbox(1));
  lightbox?.addEventListener('click', (event) => {
    if (event.target === lightbox) closeLightbox();
  });

  document.addEventListener('keydown', (event) => {
    if (!lightbox || lightbox.hidden) return;
    if (event.key === 'Escape') closeLightbox();
    if (event.key === 'ArrowLeft') stepLightbox(-1);
    if (event.key === 'ArrowRight') stepLightbox(1);
  });

  let lightboxSwipeX = null;
  lightbox?.addEventListener('pointerdown', (event) => {
    lightboxSwipeX = event.clientX;
  });
  lightbox?.addEventListener('pointerup', (event) => {
    if (lightboxSwipeX === null) return;
    const delta = event.clientX - lightboxSwipeX;
    if (Math.abs(delta) > 52) stepLightbox(delta > 0 ? -1 : 1);
    lightboxSwipeX = null;
  });

  // Exotic collection
  const exoticItems = Array.from(document.querySelectorAll('.exotic-card')).map((card) => {
    const img = card.querySelector('img');
    return {
      src: img?.getAttribute('src') || '',
      alt: img?.alt || card.dataset.name || '',
      caption: card.dataset.caption || card.dataset.name || ''
    };
  });

  document.querySelectorAll('.exotic-card').forEach((card, index) => {
    card.addEventListener('click', () => openLightbox(exoticItems, index, card));
  });

  // Showroom gallery
  const showroomItems = Array.from(document.querySelectorAll('.showroom-item')).map((item) => {
    const img = item.querySelector('img');
    return {
      src: img?.getAttribute('src') || '',
      alt: img?.alt || item.dataset.caption || '',
      caption: item.dataset.caption || ''
    };
  });

  document.querySelectorAll('.showroom-item').forEach((item, index) => {
    item.addEventListener('click', () => openLightbox(showroomItems, index, item));
  });

  // Editorial images (materials and finishing details)
  document.querySelectorAll('figure[data-cursor="view"]').forEach((figure) => {
    const img = figure.querySelector('img');
    if (!img) return;
    figure.setAttribute('role', 'button');
    figure.setAttribute('tabindex', '0');
    figure.setAttribute('aria-label', `Ampliar imagem: ${img.alt}`);

    const open = () => {
      openLightbox(
        [
          {
            src: img.getAttribute('src') || '',
            alt: img.alt,
            caption: img.alt
          }
        ],
        0,
        figure
      );
    };

    figure.addEventListener('click', open);
    figure.addEventListener('keydown', (event) => {
      if (event.key === 'Enter' || event.key === ' ') {
        event.preventDefault();
        open();
      }
    });
  });

  // Leather texture full-screen view
  leatherViewer?.addEventListener('click', () => {
    const data = leatherData[activeLeather];
    const color = data.colors[activeColorIndex];
    openLightbox(
      [
        {
          src: data.img,
          alt: `Textura de couro ${data.name} na cor ${color.name}.`,
          caption: `${data.name} · ${color.name}`,
          tint: color.hex,
          tintOpacity: color.opacity,
          sheen: activeLeather === 'cromo'
        }
      ],
      0,
      leatherViewer
    );
  });

  /* ------------------------------------------------------------------------
     Option swatches (sole colours)
     ------------------------------------------------------------------------ */

  document.querySelectorAll('.option-card--swatch').forEach((card) => {
    const buttons = Array.from(card.querySelectorAll('.swatch-mini__item'));
    const label = card.querySelector('.swatch-mini__label');
    const img = card.querySelector('.option-card__media img');

    buttons.forEach((button) => {
      button.addEventListener('click', () => {
        buttons.forEach((item) => {
          const isActive = item === button;
          item.classList.toggle('is-active', isActive);
          item.setAttribute('aria-pressed', String(isActive));
        });
        if (label) label.textContent = button.dataset.tone || '';

        const nextSrc = button.dataset.img;
        if (img && nextSrc && img.getAttribute('src') !== nextSrc) {
          const nextAlt = button.dataset.alt;
          const swap = () => {
            img.src = nextSrc;
            if (nextAlt) img.alt = nextAlt;
          };

          if (reducedMotion) {
            swap();
          } else {
            img.style.opacity = '0';
            const done = () => {
              img.removeEventListener('transitionend', done);
              swap();
              requestAnimationFrame(() => {
                img.style.opacity = '';
              });
            };
            img.addEventListener('transitionend', done, { once: true });
            window.setTimeout(() => {
              if (img.style.opacity === '0') done();
            }, 260);
          }
        }
      });
    });
  });

  /* ------------------------------------------------------------------------
     Showroom 40 imagens — Desktop carousel + Mobile "Ver mais" + Lightbox
     ------------------------------------------------------------------------ */
  (function() {
    // Configurações (ajustáveis via :root no CSS ou aqui)
    const DESKTOP_POR_PAGINA = 10;   // 5 colunas × 2 linhas
    const MOBILE_INICIAL = 6;        // 3×2
    const MOBILE_INCREMENTO = 6;     // sempre par

    const grid = document.getElementById('showroom-grid');
    const carousel = document.getElementById('showroom-carousel');
    const nav = document.getElementById('showroom-nav');
    const loadMoreBtn = document.getElementById('showroom-loadmore');
    const counterEl = document.getElementById('showroom-counter');
    const lightbox = document.getElementById('lightbox');
    const lightboxImg = document.getElementById('lightbox-img');
    const lightboxClose = document.getElementById('lightbox-close');
    const lightboxPrev = document.getElementById('lightbox-prev');
    const lightboxNext = document.getElementById('lightbox-next');
    const lightboxCounter = document.getElementById('lightbox-count');

    if (!grid || !showroomImages || !showroomImages.length) return;

    const total = showroomImages.length;
    let isDesktop = window.innerWidth > 640;

    // ---- 1) Build grid (lazy) ----
    function buildGrid(count) {
      grid.innerHTML = '';
      for (let i = 0; i < Math.min(count, total); i++) {
        const img = showroomImages[i];
        const card = document.createElement('article');
        card.className = 'showroom-card reveal';
        card.setAttribute('role', 'listitem');
        card.dataset.index = i;
        card.innerHTML = `
          <figure class="showroom-card__media">
            <img src="assets/img/${img.thumb}" alt="${img.alt}" loading="lazy" decoding="async">
          </figure>
        `;
        // Click → lightbox
        card.addEventListener('click', () => openLightbox(i));
        grid.appendChild(card);
      }
    }

    // ---- 2) Desktop: paginated carousel (10 per page) ----
    let currentPage = 0;
    let totalPages = Math.ceil(total / DESKTOP_POR_PAGINA);

    function updateDesktop() {
      if (!isDesktop) return;
      const start = currentPage * DESKTOP_POR_PAGINA;
      const end = Math.min(start + DESKTOP_POR_PAGINA, total);
      buildGrid(end); // show all up to end, but we'll hide via scroll
      // Actually on desktop we want to show only current page
      // Better: build full grid but use scroll-snap on .showroom-grid
      // For simplicity: rebuild grid with only current page items
      const pageItems = showroomImages.slice(start, end);
      grid.innerHTML = '';
      pageItems.forEach((img, i) => {
        const idx = start + i;
        const card = document.createElement('article');
        card.className = 'showroom-card reveal';
        card.dataset.index = idx;
        card.innerHTML = `<figure class="showroom-card__media"><img src="assets/img/${img.thumb}" alt="${img.alt}" loading="lazy" decoding="async"></figure>`;
        card.addEventListener('click', () => openLightbox(idx));
        grid.appendChild(card);
      });
      updateDots();
      updateNavButtons();
      updateCounterDesktop();
    }

    // Dots
    function updateDots() {
      const dotsContainer = carousel.querySelector('.showroom-dots');
      if (!dotsContainer) return;
      dotsContainer.innerHTML = '';
      for (let i = 0; i < totalPages; i++) {
        const btn = document.createElement('button');
        btn.className = 'showroom-dot' + (i === currentPage ? ' is-active' : '');
        btn.setAttribute('aria-label', `Página ${i + 1}`);
        btn.addEventListener('click', () => goToPage(i));
        dotsContainer.appendChild(btn);
      }
    }

    function goToPage(i) {
      currentPage = (i + totalPages) % totalPages;
      updateDesktop();
    }

    function updateNavButtons() {
      const prevBtn = carousel.querySelector('.showroom-btn--prev');
      const nextBtn = carousel.querySelector('.showroom-btn--next');
      prevBtn.disabled = currentPage === 0;
      nextBtn.disabled = currentPage === totalPages - 1;
    }

    function updateCounterDesktop() {
      if (counterEl) {
        const start = currentPage * DESKTOP_POR_PAGINA + 1;
        const end = Math.min((currentPage + 1) * DESKTOP_POR_PAGINA, total);
        counterEl.textContent = `Exibindo ${start}–${end} de ${total}`;
      }
    }

    // ---- 3) Mobile: incremental load ----
    let mobileShown = MOBILE_INICIAL;

    function updateMobile() {
      if (isDesktop) return;
      buildGrid(mobileShown);
      updateCounterMobile();
      loadMoreBtn.hidden = mobileShown >= total;
      if (mobileShown >= total) loadMoreBtn.remove();
    }

    function updateCounterMobile() {
      if (counterEl) counterEl.textContent = `Exibindo ${Math.min(mobileShown, total)} de ${total}`;
    }

    loadMoreBtn?.addEventListener('click', () => {
      mobileShown = Math.min(mobileShown + MOBILE_INCREMENTO, total);
      updateMobile();
    });

    // ---- 4) Lightbox (todas as 40 imagens) ----
    let lightboxIndex = 0;

    function openLightbox(idx) {
      lightboxIndex = idx;
      const img = showroomImages[idx];
      lightboxImg.src = `assets/img/${img.thumb}`;
      lightboxImg.alt = img.alt;
      lightbox.hidden = false;
      document.body.style.overflow = 'hidden';
      updateLightboxCounter();
      document.addEventListener('keydown', onKeydown);
    }

    function closeLightbox() {
      lightbox.hidden = true;
      document.body.style.overflow = '';
      document.removeEventListener('keydown', onKeydown);
    }

    function navigateLightbox(dir) {
      lightboxIndex = (lightboxIndex + dir + total) % total;
      const img = showroomImages[lightboxIndex];
      lightboxImg.src = `assets/img/${img.thumb}`;
      lightboxImg.alt = img.alt;
      updateLightboxCounter();
    }

    function updateLightboxCounter() {
      if (lightboxCounter) lightboxCounter.textContent = `${lightboxIndex + 1} / ${total}`;
    }

    function onKeydown(e) {
      if (e.key === 'Escape') closeLightbox();
      else if (e.key === 'ArrowLeft') navigateLightbox(-1);
      else if (e.key === 'ArrowRight') navigateLightbox(1);
    }

    lightboxClose?.addEventListener('click', closeLightbox);
    lightboxPrev?.addEventListener('click', () => navigateLightbox(-1));
    lightboxNext?.addEventListener('click', () => navigateLightbox(1));
    lightbox?.addEventListener('click', (e) => { if (e.target === lightbox) closeLightbox(); });

    // ---- 5) Responsive switch ----
    function handleResize() {
      const wasDesktop = isDesktop;
      isDesktop = window.innerWidth > 640;
      if (wasDesktop !== isDesktop) {
        if (isDesktop) {
          currentPage = 0;
          updateDesktop();
          nav.style.display = 'flex';
          loadMoreBtn.hidden = true;
        } else {
          mobileShown = MOBILE_INICIAL;
          updateMobile();
          nav.style.display = 'none';
          loadMoreBtn.hidden = false;
        }
      }
    }
    window.addEventListener('resize', handleResize);

    // ---- Trigger reveal animation after grid builds ----
    function triggerReveal() {
      const reveals = document.querySelectorAll('.reveal');
      reveals.forEach((el, i) => {
        el.style.transitionDelay = `${i * 0.05}s`;
        el.classList.add('is-visible');
      });
    }

    // ---- Initial ----
    if (isDesktop) {
      updateDesktop();
      triggerReveal();
      loadMoreBtn.hidden = true;
    } else {
      updateMobile();
      triggerReveal();
      nav.style.display = 'none';
    }
  })();

  /* ------------------------------------------------------------------------
     Initial calculations after fonts load
     ------------------------------------------------------------------------ */

  window.requestAnimationFrame(() => {
    updateTabLine();
    updateProcess();
    updateModelControls();
  });
})();
