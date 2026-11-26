<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core"%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Lỗi ${status}</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="<c:url value='/static/css/app.css'/>" rel="stylesheet">
</head>
<body>
<div class="container py-5 text-center">
    <div class="display-1 fw-bold text-brand">${status}</div>
    <h1 class="h3 fw-bold mb-2"><c:out value="${title}" /></h1>
    <p class="text-secondary mb-4">
        <c:choose>
            <c:when test="${status == 403}">Tài khoản của bạn không có quyền truy cập chức năng này.</c:when>
            <c:when test="${status == 404}">Đường dẫn bạn yêu cầu không tồn tại.</c:when>
            <c:otherwise>Đã có lỗi xảy ra, vui lòng thử lại sau.</c:otherwise>
        </c:choose>
    </p>
    <a href="<c:url value='/'/>" class="btn btn-brand"><i class="bi bi-house"></i> Về trang chủ</a>
</div>
</body>
</html>
