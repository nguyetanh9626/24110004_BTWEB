<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!-- Hộp thoại xác nhận dùng chung (static/js/app.js) -->
<div class="modal fade" id="confirmModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content border-0 rounded-4">
            <div class="modal-body p-4 text-center">
                <div class="display-6 text-danger mb-2"><i class="bi bi-exclamation-octagon"></i></div>
                <h5 class="fw-bold">Xác nhận xóa</h5>
                <p class="confirm-message text-secondary mb-0"></p>
            </div>
            <div class="modal-footer border-0 justify-content-center pb-4 pt-0">
                <button type="button" class="btn btn-light px-4" data-bs-dismiss="modal">Hủy</button>
                <button type="button" class="btn btn-danger px-4 btn-confirm">Xóa</button>
            </div>
        </div>
    </div>
</div>
