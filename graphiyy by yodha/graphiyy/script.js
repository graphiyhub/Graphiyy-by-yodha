document.addEventListener("DOMContentLoaded", () => {
  const header = document.querySelector(".site-header");
  const navToggle = document.querySelector(".nav-toggle");
  const navLinks = document.querySelectorAll(".nav-links a");
  const form = document.getElementById("buddy-form");
  const nameInput = document.getElementById("full-name");
  const departmentInput = document.getElementById("department");
  const message = document.getElementById("form-message");
  const submitButton = form.querySelector(".submit-button");
  const result = document.getElementById("buddy-result");
  const returnButton = document.getElementById("return-button");

  window.addEventListener("scroll", () => {
    header.classList.toggle("scrolled", window.scrollY > 24);
  });

  navToggle.addEventListener("click", () => {
    const isOpen = document.body.classList.toggle("nav-open");
    navToggle.setAttribute("aria-expanded", String(isOpen));
  });
  navLinks.forEach((link) => link.addEventListener("click", () => {
    document.body.classList.remove("nav-open");
    navToggle.setAttribute("aria-expanded", "false");
  }));

  const observer = new IntersectionObserver((entries) => {
    entries.forEach((entry) => {
      if (entry.isIntersecting) {
        entry.target.classList.add("visible");
        observer.unobserve(entry.target);
      }
    });
  }, { threshold: 0.12 });
  document.querySelectorAll(".reveal").forEach((element) => observer.observe(element));

  function setLoading(isLoading) {
    submitButton.classList.toggle("loading", isLoading);
    submitButton.disabled = isLoading;
  }

  function showError(text) {
    message.textContent = text;
  }

  function initials(fullName) {
  return fullName
    .trim()
    .split(/\s+/)
    .slice(0, 2)
    .map((part) => part.charAt(0).toUpperCase())
    .join("");
}

  // Explicit submit handler uses the database RPC for every assignment.
  form.onsubmit = async (event) => {
    event.preventDefault();
    showError("");
    nameInput.classList.remove("invalid");
    departmentInput.classList.remove("invalid");

    const fullName = nameInput.value.trim();
    const department = departmentInput.value;
    if (fullName.length < 2) {
      nameInput.classList.add("invalid");
      showError("Please enter your full name.");
      nameInput.focus();
      return;
    }
    if (!department) {
      departmentInput.classList.add("invalid");
      showError("Please select your department.");
      departmentInput.focus();
      return;
    }
    if (!window.graphiyySupabase) {
      showError("Registration is not configured yet. Please add the Supabase URL and public key.");
      return;
    }

    setLoading(true);
    try {
      const { data, error } = await window.graphiyySupabase.rpc("assign_buddy", {
        p_full_name: fullName,
        p_department: department
      });

      if (error) throw error;
      if (!data || data.length !== 1) throw new Error("The assignment response was invalid.");

      const response = data[0];
      if (!response.success) {
        showError(response.message || "We could not complete your registration.");
        return;
      }

      document.getElementById("buddy-name").textContent = response.buddy_name;
      document.getElementById("buddy-department").textContent = response.buddy_department;
      document.getElementById("buddy-code").textContent = response.buddy_employee_code;
      document.getElementById("buddy-initials").textContent = initials(response.buddy_name);
      form.hidden = true;
      result.hidden = false;
      result.scrollIntoView({ behavior: "smooth", block: "center" });
    } catch (error) {
      console.error(error);
      showError("Registration could not be completed. Please try again.");
    } finally {
      setLoading(false);
    }
  };

  nameInput.addEventListener("input", () => nameInput.classList.remove("invalid"));
  departmentInput.addEventListener("change", () => departmentInput.classList.remove("invalid"));

  returnButton.addEventListener("click", () => {
    result.hidden = true;
    form.hidden = false;
    form.reset();
    showError("");
    document.getElementById("top").scrollIntoView({ behavior: "smooth" });
  });
});
