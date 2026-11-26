<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/views/common/taglib.jsp"%>
<c:set var="uri" value="${currentUri}" />
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title><sitemesh:write property="title" /> | JSP Management</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="<c:url value='/static/css/app.css'/>" rel="stylesheet">
    <sitemesh:write property="head" />
</head>
<body>
<!-- ===== HEADER ===== -->
<nav class="navbar navbar-expand-lg navbar-web sticky-top">
    <div class="container">
        <a class="navbar-brand d-flex align-items-center gap-2" href="<c:url value='/'/>">
            <i class="bi bi-grid-1x2-fill"></i> JSP Management
        </a>
        <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#mainNav"
                aria-controls="mainNav" aria-expanded="false" aria-label="Menu">
            <span class="navbar-toggler-icon"></span>
        </button>
        <div class="collapse navbar-collapse" id="mainNav">
            <!-- ===== MENU: chỉ hiện chức năng phù hợp quyền ===== -->
            <ul class="navbar-nav me-auto mb-2 mb-lg-0">
                <li class="nav-item">
                    <a class="nav-link ${uri == '/' ? 'active' : ''}" href="<c:url value='/'/>"><i class="bi bi-house"></i> Trang chủ</a>
                </li>
                <sec:authorize access="isAuthenticated()">
                    <li class="nav-item">
                        <a class="nav-link ${uri == '/home' ? 'active' : ''}" href="<c:url value='/home'/>"><i class="bi bi-speedometer"></i> Bảng tin</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link ${fn:startsWith(uri, '/categories') ? 'active' : ''}" href="<c:url value='/categories'/>"><i class="bi bi-tags"></i> Danh mục</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link ${uri == '/profile' ? 'active' : ''}" href="<c:url value='/profile'/>"><i class="bi bi-person"></i> Hồ sơ</a>
                    </li>
                </sec:authorize>
                <sec:authorize access="hasRole('ADMIN')">
                    <li class="nav-item">
                        <a class="nav-link text-danger" href="<c:url value='/admin'/>"><i class="bi bi-shield-lock"></i> Trang quản trị</a>
                    </li>
                </sec:authorize>
            </ul>

            <sec:authorize access="isAnonymous()">
                <div class="d-flex gap-2">
                    <a class="btn btn-outline-secondary" href="<c:url value='/login'/>">Đăng nhập</a>
                    <a class="btn btn-brand" href="<c:url value='/register'/>">Đăng ký</a>
                </div>
            </sec:authorize>
            <sec:authorize access="isAuthenticated()">
                <div class="dropdown">
                    <a class="d-flex align-items-center gap-2 text-decoration-none text-dark dropdown-toggle" href="#"
                       data-bs-toggle="dropdown" aria-expanded="false">
                        <span class="avatar">${fn:toUpperCase(fn:substring(currentUser.username, 0, 1))}</span>
                        <span class="d-none d-md-inline"><c:out value="${currentUser.fullName}" /></span>
                    </a>
                    <ul class="dropdown-menu dropdown-menu-end shadow border-0">
                        <li class="px-3 py-2 small text-secondary">
                            Đăng nhập: <strong><sec:authentication property="name" /></strong><br>
                            Quyền: <span class="badge ${currentUser.admin ? 'text-bg-danger' : 'text-bg-primary'}">${currentUser.role.name}</span>
                        </li>
                        <li><hr class="dropdown-divider"></li>
                        <li><a class="dropdown-item" href="<c:url value='/profile'/>"><i class="bi bi-person-gear"></i> Hồ sơ cá nhân</a></li>
                        <li>
                            <form action="<c:url value='/logout'/>" method="post" class="m-0">
                                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}" />
                                <button type="submit" class="dropdown-item text-danger"><i class="bi bi-box-arrow-right"></i> Đăng xuất</button>
                            </form>
                        </li>
                    </ul>
                </div>
            </sec:authorize>
        </div>
    </div>
</nav>

<!-- ===== NỘI DUNG CHÍNH ===== -->
<main class="web-main py-4">
    <div class="container">
        <sitemesh:write property="body" />
    </div>
</main>

<!-- ===== FOOTER ===== -->
<footer class="site-footer py-4 mt-auto">
    <div class="container d-flex flex-column flex-md-row justify-content-between gap-2">
        <span>&copy; 2026 SpringBoot JSP Management &middot; Spring Boot 4 + JSP/JSTL + SiteMesh 3</span>
        <span>Trường ĐH Sư phạm Kỹ thuật TP.HCM &middot; Lập trình Web</span>
    </div>
</footer>

<jsp:include page="/WEB-INF/views/common/confirm-modal.jsp" />
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script src="<c:url value='/static/js/app.js'/>"></script>
</body>
</html>
