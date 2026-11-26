<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/views/common/taglib.jsp"%>
<html>
<head><title>Trang chủ người dùng</title></head>
<body>
<div class="row g-4">
    <div class="col-lg-4">
        <div class="card h-100">
            <div class="card-body p-4 text-center">
                <span class="avatar mb-3" style="width:72px;height:72px;font-size:1.8rem">${fn:toUpperCase(fn:substring(currentUser.username, 0, 1))}</span>
                <h2 class="h5 fw-bold mb-1"><c:out value="${currentUser.fullName}" /></h2>
                <p class="text-secondary mb-2">@<c:out value="${currentUser.username}" /></p>
                <span class="badge ${currentUser.admin ? 'text-bg-danger' : 'text-bg-primary'} mb-3">${currentUser.role.name}</span>
                <ul class="list-unstyled text-start small mb-4">
                    <li class="mb-2"><i class="bi bi-envelope text-brand me-2"></i><c:out value="${currentUser.email}" /></li>
                    <li><i class="bi bi-calendar-check text-brand me-2"></i>Tham gia:
                        ${fn:substring(currentUser.createdAt, 0, 10)}</li>
                </ul>
                <a href="<c:url value='/profile'/>" class="btn btn-outline-secondary w-100"><i class="bi bi-pencil"></i> Cập nhật hồ sơ</a>
            </div>
        </div>
    </div>
    <div class="col-lg-8">
        <div class="card mb-4">
            <div class="card-body p-4">
                <h1 class="h4 fw-bold">Xin chào, <c:out value="${currentUser.fullName}" />!</h1>
                <p class="text-secondary mb-3">Đây là trang chủ dành cho người dùng. Bạn có thể xem các danh mục đang hoạt động
                    và cập nhật thông tin cá nhân của mình.</p>
                <div class="d-flex flex-wrap gap-2">
                    <a href="<c:url value='/categories'/>" class="btn btn-brand"><i class="bi bi-tags"></i> Xem danh mục (${totalCategories})</a>
                    <a href="<c:url value='/profile'/>" class="btn btn-light"><i class="bi bi-key"></i> Đổi mật khẩu</a>
                    <sec:authorize access="hasRole('ADMIN')">
                        <a href="<c:url value='/admin'/>" class="btn btn-danger"><i class="bi bi-shield-lock"></i> Trang quản trị</a>
                    </sec:authorize>
                </div>
            </div>
        </div>
        <div class="card">
            <div class="card-header d-flex justify-content-between align-items-center py-3">
                <span class="fw-semibold">Danh mục mới</span>
                <a href="<c:url value='/categories'/>" class="small text-decoration-none">Xem tất cả</a>
            </div>
            <div class="card-body">
                <c:if test="${empty categories}"><p class="text-secondary mb-0">Chưa có danh mục.</p></c:if>
                <div class="row row-cols-2 row-cols-md-4 g-3">
                    <c:forEach items="${categories}" var="cate">
                        <div class="col text-center">
                            <c:choose>
                                <c:when test="${not empty cate.imageUrl}"><img class="thumb-lg mb-2" style="width:80px;height:80px" src="<c:url value='${cate.imageUrl}'/>" alt=""></c:when>
                                <c:otherwise><span class="thumb-empty mb-2" style="width:80px;height:80px"><i class="bi bi-image"></i></span></c:otherwise>
                            </c:choose>
                            <div class="small fw-semibold"><c:out value="${cate.name}" /></div>
                        </div>
                    </c:forEach>
                </div>
            </div>
        </div>
    </div>
</div>
</body>
</html>
