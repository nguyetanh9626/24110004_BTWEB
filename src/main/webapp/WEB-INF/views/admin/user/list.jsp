<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/views/common/taglib.jsp"%>
<html>
<head><title>Quản lý User</title></head>
<body>
<div class="card">
    <div class="card-header py-3 d-flex flex-column flex-md-row gap-3 justify-content-between align-items-md-center">
        <form action="<c:url value='/admin/users/searchpaginated'/>" method="get" class="d-flex gap-2 flex-grow-1" style="max-width:560px">
            <input type="hidden" name="size" value="${userPage.size}">
            <div class="input-group">
                <span class="input-group-text bg-white"><i class="bi bi-search"></i></span>
                <input type="text" name="keyword" class="form-control" value="<c:out value='${keyword}'/>"
                       placeholder="Tìm theo username, họ tên hoặc email">
            </div>
            <button class="btn btn-brand text-nowrap">Search</button>
            <c:if test="${not empty keyword}">
                <a class="btn btn-light text-nowrap" href="<c:url value='/admin/users/searchpaginated?size=${userPage.size}'/>">Xóa lọc</a>
            </c:if>
        </form>
        <a href="<c:url value='/admin/users/add'/>" class="btn btn-success text-nowrap"><i class="bi bi-person-plus"></i> Thêm tài khoản</a>
    </div>
    <div class="card-body">
        <jsp:include page="/WEB-INF/views/common/alert.jsp" />

        <c:if test="${not empty keyword}">
            <p class="text-secondary small">Kết quả tìm kiếm cho "<strong><c:out value="${keyword}" /></strong>":
                ${userPage.totalElements} tài khoản</p>
        </c:if>

        <c:if test="${!userPage.hasContent()}">
            <div class="text-center text-secondary py-5">
                <i class="bi bi-person-x fs-1 d-block mb-2"></i>
                Không tìm thấy tài khoản nào<c:if test="${not empty keyword}"> phù hợp với từ khóa "<c:out value="${keyword}" />"</c:if>.
            </div>
        </c:if>

        <c:if test="${userPage.hasContent()}">
            <div class="table-responsive">
                <table class="table table-hover align-middle">
                    <thead>
                    <tr>
                        <th>STT</th>
                        <th>ID</th>
                        <th>Họ tên</th>
                        <th>Username</th>
                        <th>Email</th>
                        <th>Role</th>
                        <th>Trạng thái</th>
                        <th class="text-end">Thao tác</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach items="${userPage.content}" var="u" varStatus="STT">
                        <tr>
                            <td class="text-secondary">${userPage.number * userPage.size + STT.index + 1}</td>
                            <td>${u.id}</td>
                            <td>
                                <div class="d-flex align-items-center gap-2">
                                    <span class="avatar">${fn:toUpperCase(fn:substring(u.username, 0, 1))}</span>
                                    <span class="fw-semibold"><c:out value="${u.fullName}" /></span>
                                </div>
                            </td>
                            <td><c:out value="${u.username}" />
                                <c:if test="${u.username == currentUser.username}"><span class="badge text-bg-light border">Bạn</span></c:if>
                            </td>
                            <td><c:out value="${u.email}" /></td>
                            <td><span class="badge ${u.admin ? 'text-bg-danger' : 'text-bg-primary'}">${u.role.name}</span></td>
                            <td>
                                <span class="badge rounded-pill ${u.enabled ? 'text-bg-success' : 'text-bg-secondary'}">${u.enabled ? 'Hoạt động' : 'Bị khóa'}</span>
                            </td>
                            <td class="text-end text-nowrap">
                                <a href="<c:url value='/admin/users/edit/${u.id}'/>" class="btn btn-sm btn-outline-primary"><i class="bi bi-pencil"></i> Sửa</a>
                                <c:choose>
                                    <c:when test="${u.username == currentUser.username}">
                                        <button class="btn btn-sm btn-outline-secondary" disabled title="Không thể tự xóa tài khoản đang đăng nhập"><i class="bi bi-trash"></i> Xóa</button>
                                    </c:when>
                                    <c:otherwise>
                                        <form action="<c:url value='/admin/users/delete/${u.id}'/>" method="post" class="d-inline"
                                              data-confirm="Bạn có chắc muốn xóa tài khoản &quot;${fn:escapeXml(u.username)}&quot;?">
                                            <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}" />
                                            <input type="hidden" name="keyword" value="<c:out value='${keyword}'/>">
                                            <input type="hidden" name="page" value="${userPage.number + 1}">
                                            <input type="hidden" name="size" value="${userPage.size}">
                                            <button type="submit" class="btn btn-sm btn-outline-danger"><i class="bi bi-trash"></i> Xóa</button>
                                        </form>
                                    </c:otherwise>
                                </c:choose>
                            </td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>
        </c:if>

        <!-- ===== Phân trang ===== -->
        <div class="d-flex flex-column flex-lg-row justify-content-between align-items-lg-center gap-3 mt-3">
            <div class="d-flex align-items-center gap-3 flex-wrap">
                <form action="<c:url value='/admin/users/searchpaginated'/>" method="get" class="d-flex align-items-center gap-2">
                    <input type="hidden" name="keyword" value="<c:out value='${keyword}'/>">
                    <label for="size" class="small text-secondary text-nowrap">Page size:</label>
                    <select name="size" id="size" class="form-select form-select-sm" style="width:auto" onchange="this.form.submit()">
                        <c:forEach items="${pageSizes}" var="s">
                            <option ${userPage.size == s ? 'selected' : ''} value="${s}">${s}</option>
                        </c:forEach>
                    </select>
                </form>
                <span class="small text-secondary">
                    Trang <strong>${userPage.totalPages == 0 ? 0 : userPage.number + 1}</strong> / <strong>${userPage.totalPages}</strong>
                    &middot; Tổng ${userPage.totalElements} tài khoản
                </span>
            </div>

            <c:if test="${userPage.totalPages > 0}">
                <nav aria-label="Phân trang User">
                    <ul class="pagination pagination-sm mb-0">
                        <c:url var="prevUrl" value="/admin/users/searchpaginated">
                            <c:param name="keyword" value="${keyword}" />
                            <c:param name="size" value="${userPage.size}" />
                            <c:param name="page" value="${userPage.number}" />
                        </c:url>
                        <li class="page-item ${userPage.first ? 'disabled' : ''}">
                            <a class="page-link" href="${userPage.first ? '#' : prevUrl}">&laquo; Previous</a>
                        </li>
                        <c:forEach items="${pageNumbers}" var="pageNumber">
                            <li class="${pageNumber == userPage.number + 1 ? 'page-item active' : 'page-item'}">
                                <c:url var="pageUrl" value="/admin/users/searchpaginated">
                                    <c:param name="keyword" value="${keyword}" />
                                    <c:param name="size" value="${userPage.size}" />
                                    <c:param name="page" value="${pageNumber}" />
                                </c:url>
                                <a class="page-link" href="${pageUrl}">${pageNumber}</a>
                            </li>
                        </c:forEach>
                        <c:url var="nextUrl" value="/admin/users/searchpaginated">
                            <c:param name="keyword" value="${keyword}" />
                            <c:param name="size" value="${userPage.size}" />
                            <c:param name="page" value="${userPage.number + 2}" />
                        </c:url>
                        <li class="page-item ${userPage.last ? 'disabled' : ''}">
                            <a class="page-link" href="${userPage.last ? '#' : nextUrl}">Next &raquo;</a>
                        </li>
                    </ul>
                </nav>
            </c:if>
        </div>
    </div>
</div>
</body>
</html>
