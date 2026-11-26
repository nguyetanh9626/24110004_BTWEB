<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/views/common/taglib.jsp"%>
<html>
<head><title>Trang chủ</title></head>
<body>
<section class="hero p-4 p-md-5 mb-4">
    <div class="row align-items-center g-4">
        <div class="col-lg-7">
            <span class="badge bg-light text-dark mb-3">Spring Boot 4 · JSP/JSTL · SiteMesh 3</span>
            <h1 class="display-6 fw-bold">Hệ thống quản lý danh mục và tài khoản</h1>
            <p class="lead opacity-75 mb-4">Đăng ký, đăng nhập, phân quyền ADMIN/USER, CRUD Category và User
                với tìm kiếm, phân trang thực hiện trực tiếp tại cơ sở dữ liệu.</p>
            <sec:authorize access="isAnonymous()">
                <a href="<c:url value='/register'/>" class="btn btn-light btn-lg me-2"><i class="bi bi-person-plus"></i> Đăng ký</a>
                <a href="<c:url value='/login'/>" class="btn btn-outline-light btn-lg"><i class="bi bi-box-arrow-in-right"></i> Đăng nhập</a>
            </sec:authorize>
            <sec:authorize access="isAuthenticated()">
                <p class="mb-3">Xin chào, <strong><c:out value="${currentUser.fullName}" /></strong>!</p>
                <a href="<c:url value='/home'/>" class="btn btn-light btn-lg me-2"><i class="bi bi-speedometer"></i> Vào bảng tin</a>
                <sec:authorize access="hasRole('ADMIN')">
                    <a href="<c:url value='/admin'/>" class="btn btn-outline-light btn-lg"><i class="bi bi-shield-lock"></i> Trang quản trị</a>
                </sec:authorize>
            </sec:authorize>
        </div>
        <div class="col-lg-5 text-center d-none d-lg-block">
            <i class="bi bi-grid-1x2" style="font-size:9rem;opacity:.35"></i>
        </div>
    </div>
</section>

<div class="d-flex justify-content-between align-items-end mb-3">
    <div>
        <h2 class="h4 fw-bold mb-0">Danh mục nổi bật</h2>
        <small class="text-secondary">${totalCategories} danh mục đang hoạt động</small>
    </div>
    <sec:authorize access="isAuthenticated()">
        <a href="<c:url value='/categories'/>" class="btn btn-sm btn-outline-secondary">Xem tất cả <i class="bi bi-arrow-right"></i></a>
    </sec:authorize>
</div>

<c:choose>
    <c:when test="${empty categories}">
        <div class="alert alert-light border">Chưa có danh mục nào.</div>
    </c:when>
    <c:otherwise>
        <div class="row row-cols-2 row-cols-md-3 row-cols-lg-6 g-3">
            <c:forEach items="${categories}" var="cate">
                <div class="col">
                    <div class="card category-card h-100">
                        <c:choose>
                            <c:when test="${not empty cate.imageUrl}">
                                <img src="<c:url value='${cate.imageUrl}'/>" alt="<c:out value='${cate.name}'/>">
                            </c:when>
                            <c:otherwise>
                                <div class="d-flex align-items-center justify-content-center bg-light" style="height:140px;border-radius:.9rem .9rem 0 0">
                                    <i class="bi bi-image text-secondary fs-1"></i></div>
                            </c:otherwise>
                        </c:choose>
                        <div class="card-body p-2 text-center">
                            <div class="fw-semibold small"><c:out value="${cate.name}" /></div>
                        </div>
                    </div>
                </div>
            </c:forEach>
        </div>
    </c:otherwise>
</c:choose>
</body>
</html>
