/* ==========================================================
   script.js
   Small, dependency-free behaviors for the portfolio page:
   1. Typewriter effect for the rotating role text
   2. Mobile navigation toggle
   3. Active nav-link highlighting while scrolling
   4. Reveal-on-scroll animation for sections and cards
   ========================================================== */

document.addEventListener("DOMContentLoaded", () => {
  initTypingEffect();
  initMobileNav();
  initScrollSpy();
  initRevealOnScroll();
  initFooterYear();
});

/* ---------- 1. Typewriter effect ---------- */
function initTypingEffect() {
  const target = document.getElementById("typed-role");
  if (!target) return;

  const roles = [
    "Software Engineer",
    "Android Developer",
    "Kotlin Enthusiast",
    "Problem Solver",
  ];

  const TYPE_SPEED = 90;
  const DELETE_SPEED = 45;
  const HOLD_TIME = 1400;

  let roleIndex = 0;
  let charIndex = 0;
  let isDeleting = false;

  function tick() {
    const currentRole = roles[roleIndex];

    if (isDeleting) {
      charIndex--;
    } else {
      charIndex++;
    }

    target.textContent = currentRole.substring(0, charIndex);

    let delay = isDeleting ? DELETE_SPEED : TYPE_SPEED;

    if (!isDeleting && charIndex === currentRole.length) {
      isDeleting = true;
      delay = HOLD_TIME;
    } else if (isDeleting && charIndex === 0) {
      isDeleting = false;
      roleIndex = (roleIndex + 1) % roles.length;
      delay = 300;
    }

    setTimeout(tick, delay);
  }

  tick();
}

/* ---------- 2. Mobile navigation toggle ---------- */
function initMobileNav() {
  const hamburger = document.getElementById("hamburger");
  const navbar = document.getElementById("navbar");
  if (!hamburger || !navbar) return;

  const toggleNav = () => {
    navbar.classList.toggle("active");
    const isOpen = navbar.classList.contains("active");
    hamburger.setAttribute("aria-expanded", isOpen);
    hamburger.innerHTML = isOpen
      ? '<i class="fa-solid fa-xmark"></i>'
      : '<i class="fa-solid fa-bars"></i>';
  };

  hamburger.addEventListener("click", toggleNav);
  hamburger.addEventListener("keydown", (event) => {
    if (event.key === "Enter" || event.key === " ") {
      event.preventDefault();
      toggleNav();
    }
  });

  // Close the menu whenever a link is tapped
  navbar.querySelectorAll("a").forEach((link) => {
    link.addEventListener("click", () => {
      if (navbar.classList.contains("active")) toggleNav();
    });
  });
}

/* ---------- 3. Active nav-link highlighting ---------- */
function initScrollSpy() {
  const sections = document.querySelectorAll("section[id]");
  const navLinks = document.querySelectorAll("#navbar a");
  if (!sections.length || !navLinks.length) return;

  const setActive = (id) => {
    navLinks.forEach((link) => {
      link.classList.toggle("active", link.getAttribute("href") === `#${id}`);
    });
  };

  const observer = new IntersectionObserver(
    (entries) => {
      entries.forEach((entry) => {
        if (entry.isIntersecting) setActive(entry.target.id);
      });
    },
    { rootMargin: "-45% 0px -50% 0px", threshold: 0 },
  );

  sections.forEach((section) => observer.observe(section));
}

/* ---------- 4. Reveal-on-scroll animation ---------- */
function initRevealOnScroll() {
  const revealTargets = document.querySelectorAll(
    ".service-card, .skill-group, .project-card, .edu-card, .timeline-item, .contact-card",
  );
  revealTargets.forEach((el) => el.classList.add("reveal"));

  const observer = new IntersectionObserver(
    (entries) => {
      entries.forEach((entry) => {
        if (entry.isIntersecting) {
          entry.target.classList.add("in-view");
          observer.unobserve(entry.target);
        }
      });
    },
    { threshold: 0.15 },
  );

  revealTargets.forEach((el) => observer.observe(el));
}

/* ---------- Footer year ---------- */
function initFooterYear() {
  const yearEl = document.getElementById("year");
  if (yearEl) yearEl.textContent = new Date().getFullYear();
}
