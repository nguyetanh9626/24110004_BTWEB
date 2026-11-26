<%@ page pageEncoding="UTF-8"%>
<%-- Phần form dùng chung cho add.jsp và edit.jsp (được include tĩnh bên trong <form:form>) --%>
<form:hidden path="id" />
<div class="row g-4">
    <div class="col-lg-8">
        <div class="mb-3">
            <label for="name" class="form-label">Tên Category <span class="text-danger">*</span></label>
            <form:input path="name" cssClass="form-control" cssErrorClass="form-control is-invalid" placeholder="vd: Điện thoại" />
            <form:errors path="name" cssClass="invalid-feedback" element="div" />
        </div>
        <div class="mb-3">
            <label for="description" class="form-label">Mô tả</label>
            <form:textarea path="description" rows="3" cssClass="form-control" cssErrorClass="form-control is-invalid" />
            <form:errors path="description" cssClass="invalid-feedback" element="div" />
        </div>
        <div class="mb-3">
            <label class="form-label d-block">Trạng thái <span class="text-danger">*</span></label>
            <div class="form-check form-check-inline">
                <form:radiobutton path="status" value="true" cssClass="form-check-input" id="statusActive" />
                <label class="form-check-label" for="statusActive">Hoạt động</label>
            </div>
            <div class="form-check form-check-inline">
                <form:radiobutton path="status" value="false" cssClass="form-check-input" id="statusHidden" />
                <label class="form-check-label" for="statusHidden">Ẩn</label>
            </div>
            <form:errors path="status" cssClass="text-danger small d-block" element="div" />
        </div>
    </div>
    <div class="col-lg-4">
        <label class="form-label">Hình ảnh</label>
        <div class="text-center mb-3">
            <c:choose>
                <c:when test="${not empty currentImageUrl}">
                    <img id="imagePreview" class="thumb-lg" src="<c:url value='${currentImageUrl}'/>" alt="Ảnh hiện tại">
                </c:when>
                <c:otherwise>
                    <img id="imagePreview" class="thumb-lg d-none" src="" alt="Xem trước">
                </c:otherwise>
            </c:choose>
        </div>
        <div class="mb-2">
            <label for="imageFile" class="form-label small text-secondary">Chọn file ảnh (jpg, png, gif, webp, svg; tối đa 5MB)</label>
            <input type="file" id="imageFile" name="imageFile" accept="image/*"
                   class="form-control ${not empty requestScope['org.springframework.validation.BindingResult.category'].getFieldError('imageFile') ? 'is-invalid' : ''}">
            <form:errors path="imageFile" cssClass="invalid-feedback" element="div" />
        </div>
        <div class="mb-2">
            <label for="images" class="form-label small text-secondary">hoặc nhập URL / đường dẫn ảnh</label>
            <form:input path="images" cssClass="form-control" cssErrorClass="form-control is-invalid" placeholder="https://... hoặc /static/images/..." />
            <form:errors path="images" cssClass="invalid-feedback" element="div" />
        </div>
        <small class="text-secondary">Nếu chọn file, file sẽ được ưu tiên.</small>
    </div>
</div>
