gsap.registerPlugin(ScrollTrigger);

const loaderCount = document.querySelector(".loader__count");
const loaderBar = document.querySelector(".loader__bar span");
const loader = document.querySelector(".loader");
const cursor = document.querySelector(".cursor");
const preview = document.querySelector(".project-preview");
const previewImage = preview.querySelector("img");

function splitHeadline() {
  document.querySelectorAll("[data-split]").forEach((element) => {
    const words = element.textContent.trim().split(/\s+/);
    element.innerHTML = words
      .map((word) => `<span class="word"><span>${word}</span></span>`)
      .join(" ");
  });
}

function runLoader() {
  const state = { progress: 0 };

  return gsap
    .timeline()
    .to(state, {
      progress: 100,
      duration: 1.15,
      ease: "power2.inOut",
      onUpdate: () => {
        const value = Math.round(state.progress);
        loaderCount.textContent = `${value}%`;
        loaderBar.style.width = `${value}%`;
      },
    })
    .to(loader, {
      yPercent: -100,
      duration: 0.9,
      ease: "power4.inOut",
    });
}

function animateIntro() {
  const words = gsap.utils.toArray(".hero-title .word span");

  gsap
    .timeline()
    .fromTo(
      ".hero__media",
      { scale: 1.08, opacity: 0.1 },
      { scale: 1, opacity: 0.42, duration: 1.5, ease: "power3.out" }
    )
    .to(
      words,
      {
        y: 0,
        duration: 1,
        stagger: 0.055,
        ease: "power4.out",
      },
      "-=1.05"
    )
    .from(
      [".eyebrow", ".discover", ".site-header"],
      {
        y: 24,
        opacity: 0,
        duration: 0.8,
        stagger: 0.08,
        ease: "power3.out",
      },
      "-=0.55"
    );
}

function wireCursor() {
  if (!window.matchMedia("(pointer: fine)").matches) return;

  const setX = gsap.quickTo(cursor, "x", { duration: 0.24, ease: "power3.out" });
  const setY = gsap.quickTo(cursor, "y", { duration: 0.24, ease: "power3.out" });

  window.addEventListener("pointermove", (event) => {
    gsap.to(cursor, { opacity: 1, duration: 0.2 });
    setX(event.clientX);
    setY(event.clientY);
  });
}

function wireProjectPreview() {
  if (!window.matchMedia("(pointer: fine)").matches) return;

  const setX = gsap.quickTo(preview, "x", { duration: 0.45, ease: "power3.out" });
  const setY = gsap.quickTo(preview, "y", { duration: 0.45, ease: "power3.out" });

  document.querySelectorAll(".project-row").forEach((row) => {
    row.addEventListener("pointerenter", () => {
      previewImage.src = row.dataset.image;
      gsap.to(preview, {
        opacity: 1,
        scale: 1,
        rotate: 0,
        duration: 0.28,
        ease: "power3.out",
      });
    });

    row.addEventListener("pointermove", (event) => {
      setX(event.clientX);
      setY(event.clientY);
    });

    row.addEventListener("pointerleave", () => {
      gsap.to(preview, {
        opacity: 0,
        scale: 0.92,
        rotate: -3,
        duration: 0.25,
        ease: "power3.inOut",
      });
    });
  });
}

function animateOnScroll() {
  gsap.to(".marquee__track", {
    xPercent: -50,
    ease: "none",
    scrollTrigger: {
      trigger: ".studio-strip",
      start: "top bottom",
      end: "bottom top",
      scrub: 0.45,
    },
  });

  gsap.utils.toArray(".studio-strip__content h2, .section-title").forEach((item) => {
    gsap.from(item, {
      y: 56,
      opacity: 0,
      duration: 0.9,
      ease: "power3.out",
      scrollTrigger: {
        trigger: item,
        start: "top 82%",
      },
    });
  });

  gsap.utils.toArray(".project-row").forEach((row) => {
    gsap.from(row.children, {
      yPercent: 105,
      opacity: 0,
      duration: 0.75,
      stagger: 0.08,
      ease: "power4.out",
      scrollTrigger: {
        trigger: row,
        start: "top 86%",
      },
    });
  });

  gsap.from(".service-grid section", {
    y: 60,
    opacity: 0,
    duration: 0.9,
    stagger: 0.12,
    ease: "power3.out",
    scrollTrigger: {
      trigger: ".service-grid",
      start: "top 78%",
    },
  });
}

splitHeadline();
wireCursor();
wireProjectPreview();
runLoader().then(() => {
  animateIntro();
  animateOnScroll();
});
