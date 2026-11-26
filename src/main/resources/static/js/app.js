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

    /* Tự ẩn thông báo thành công sau 5 giây */
    document.querySelectorAll('.alert-success.auto-hide').forEach(function (el) {
        setTimeout(function () {
            if (typeof bootstrap !== 'undefined') {
                bootstrap.Alert.getOrCreateInstance(el).close();
            }
        }, 5000);
    });
});
