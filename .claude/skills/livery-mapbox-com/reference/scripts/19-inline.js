function waitForGSAP(callback) {
    if (typeof gsap !== 'undefined') {
      callback();
    } else {
      setTimeout(() => waitForGSAP(callback), 50);
    }
  }