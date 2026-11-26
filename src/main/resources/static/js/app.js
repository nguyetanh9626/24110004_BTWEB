/* Xác nhận trước khi xóa: mọi form có data-confirm sẽ hiện hộp thoại Bootstrap trước khi gửi. */
document.addEventListener('DOMContentLoaded', function () {
    var modalEl = document.getElementById('confirmModal');
    var pendingForm = null;

    document.querySelectorAll('form[data-confirm]').forEach(function (form) {
        form.addEventListener('submit', function (e) {
            if (form.dataset.confirmed === 'true') {
                return;
            }
            e.preventDefault();
            var message = form.getAttribute('data-confirm');
            if (!modalEl || typeof bootstrap === 'undefined') {
                if (window.confirm(message)) {
                    form.dataset.confirmed = 'true';
                    form.submit();
                }
                return;
            }
            pendingForm = form;
            modalEl.querySelector('.confirm-message').textContent = message;
            bootstrap.Modal.getOrCreateInstance(modalEl).show();
        });
    });

    if (modalEl) {
        modalEl.querySelector('.btn-confirm').addEventListener('click', function () {
            if (pendingForm) {
                pendingForm.dataset.confirmed = 'true';
                pendingForm.submit();
            }
        });
    }

    /* Xem trước ảnh khi chọn file */
    var fileInput = document.getElementById('imageFile');
    var preview = document.getElementById('imagePreview');
    if (fileInput && preview) {
        fileInput.addEventListener('change', function () {
            var f = fileInput.files && fileInput.files[0];
            if (f) {
                preview.src = URL.createObjectURL(f);
                preview.classList.remove('d-none');
            }
        });
    }

    /* Nút xem / ẩn mật khẩu cho mọi ô password */
    document.querySelectorAll('input[type="password"]').forEach(function (input) {
        var group = input.parentElement;
        if (!group.classList.contains('input-group')) {
            // Bọc ô nhập vào input-group; chuyển thông báo lỗi vào trong để Bootstrap vẫn hiển thị
            group = document.createElement('div');
            group.className = 'input-group has-validation';
            input.parentNode.insertBefore(group, input);
            group.appendChild(input);
            var next = group.nextElementSibling;
            if (next && next.classList.contains('invalid-feedback')) {
                group.appendChild(next);
            }
        }
        var btn = document.createElement('button');
        btn.type = 'button';
        btn.className = 'btn btn-outline-secondary btn-toggle-password';
        btn.setAttribute('aria-label', 'Hiện mật khẩu');
        btn.title = 'Hiện mật khẩu';
        btn.innerHTML = '<i class="bi bi-eye"></i>';
        btn.addEventListener('click', function () {
            var show = input.type === 'password';
            input.type = show ? 'text' : 'password';
            btn.innerHTML = show ? '<i class="bi bi-eye-slash"></i>' : '<i class="bi bi-eye"></i>';
            btn.title = show ? 'Ẩn mật khẩu' : 'Hiện mật khẩu';
            btn.setAttribute('aria-label', btn.title);
            input.focus();
        });
        var feedback = group.querySelector('.invalid-feedback');
        group.insertBefore(btn, feedback);
    });

    /* Tự ẩn thông báo thành công sau 5 giây */
    document.querySelectorAll('.alert-success.auto-hide').forEach(function (el) {
        setTimeout(function () {
            if (typeof bootstrap !== 'undefined') {
                bootstrap.Alert.getOrCreateInstance(el).close();
            }
        }, 5000);
    });
});
