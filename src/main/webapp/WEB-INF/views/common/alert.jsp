<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core"%>
<!-- Hiển thông báo -->
<c:if test="${message != null}">
    <c:set var="alertType" value="${empty messageType ? 'info' : messageType}" />
    <div class="alert alert-${alertType} alert-dismissible fade show d-flex align-items-center gap-2 ${alertType == 'success' ? 'auto-hide' : ''}" role="alert">
        <i class="bi ${alertType == 'success' ? 'bi-check-circle-fill' : (alertType == 'danger' ? 'bi-x-circle-fill' : 'bi-info-circle-fill')}"></i>
        <div><c:out value="${message}" /></div>
        <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Đóng"></button>
    </div>
</c:if>
<!-- Hết thông báo -->
