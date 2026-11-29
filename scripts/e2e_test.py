"""End-to-end test of SpringBoot_JSP_Management through real HTTP requests."""
import re, sys, uuid, http.cookiejar, urllib.request, urllib.parse, urllib.error

import os
BASE = os.environ.get("BASE", "http://localhost:8090")
results = []


def check(name, cond, detail=""):
    results.append((name, bool(cond)))
    print(("PASS " if cond else "FAIL ") + name + ("" if cond else "  -> " + detail[:300]))


class NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, *a, **k):
        return None


class Client:
    def __init__(self):
        self.jar = http.cookiejar.CookieJar()
        self.op = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(self.jar))
        self.nr = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(self.jar), NoRedirect)

    def _do(self, opener, url, data=None, headers=None):
        req = urllib.request.Request(BASE + url, data=data, headers=headers or {})
        try:
            r = opener.open(req)
            body = r.read()
            ct = r.headers.get("Content-Type", "")
            text = body.decode("utf-8") if ct.startswith("text/") else "<binary %d bytes %s>" % (len(body), ct)
            return r.status, r.geturl(), text, r.headers
        except urllib.error.HTTPError as e:
            return e.code, e.headers.get("Location", url), e.read().decode("utf-8", "replace"), e.headers

    def get(self, url, follow=True):
        return self._do(self.op if follow else self.nr, url)

    def post(self, url, fields, follow=True):
        data = urllib.parse.urlencode(fields).encode()
        return self._do(self.op if follow else self.nr, url, data,
                        {"Content-Type": "application/x-www-form-urlencoded"})

    def post_multipart(self, url, fields, files):
        b = "----b" + uuid.uuid4().hex
        parts = []
        for k, v in fields.items():
            parts.append(f'--{b}\r\nContent-Disposition: form-data; name="{k}"\r\n\r\n{v}\r\n'.encode())
        for k, (fn, ct, content) in files.items():
            parts.append(f'--{b}\r\nContent-Disposition: form-data; name="{k}"; filename="{fn}"\r\nContent-Type: {ct}\r\n\r\n'.encode() + content + b"\r\n")
        parts.append(f"--{b}--\r\n".encode())
        return self._do(self.op, url, b"".join(parts), {"Content-Type": "multipart/form-data; boundary=" + b})

    def csrf(self, url):
        _, _, html, _ = self.get(url)
        m = re.search(r'name="_csrf" value="([^"]+)"', html)
        return m.group(1) if m else None

    def login(self, user, pw):
        t = self.csrf("/login")
        return self.post("/login", {"username": user, "password": pw, "_csrf": t})


# ---------- 1-5: JSP, JSTL, SiteMesh, UTF-8 ----------
anon = Client()
s, u, html, h = anon.get("/")
check("01 project chay, trang chu 200", s == 200, str(s))
check("02 JSP hien thi (web/home.jsp)", "Danh mục nổi bật" in html, html[:200])
check("03 JSTL c:forEach render du lieu tu DB", html.count("category-card") >= 3, "")
check("04 SiteMesh web decorator (header+footer)", "navbar-web" in html and "site-footer" in html, "")
check("05 tieng Viet UTF-8", "Hệ thống quản lý danh mục" in html and "UTF-8" in h.get("Content-Type", ""), h.get("Content-Type"))
s, u, html, _ = anon.get("/login")
check("05b /login loai tru khoi SiteMesh", "navbar-web" not in html and "Đăng nhập" in html, "")

# ---------- 6-8: register ----------
uname = "tester" + uuid.uuid4().hex[:6]
reg = Client()
t = reg.csrf("/register")
s, u, html, _ = reg.post("/register", {"_csrf": t, "fullName": "Người Kiểm Thử", "username": uname,
                                       "email": uname + "@example.com", "password": "Test@123",
                                       "confirmPassword": "Test@123", "roleName": "ADMIN"})
check("06 dang ky thanh cong -> login + thong bao", "/login" in u and "Đăng ký tài khoản thành công" in html, u)
t = reg.csrf("/register")
s, u, html, _ = reg.post("/register", {"_csrf": t, "fullName": "X", "username": uname, "email": "other" + uname + "@example.com",
                                       "password": "Test@123", "confirmPassword": "Test@123"})
check("07 khong dang ky duoc username trung", "Tên đăng nhập đã tồn tại" in html, "")
s, u, html, _ = reg.post("/register", {"_csrf": reg.csrf("/register"), "fullName": "X", "username": uname + "x",
                                       "email": uname + "@example.com", "password": "Test@123", "confirmPassword": "Test@123"})
check("08 khong dang ky duoc email trung", "Email đã được sử dụng" in html, "")
s, u, html, _ = reg.post("/register", {"_csrf": reg.csrf("/register"), "fullName": "", "username": "ab",
                                       "email": "bad-email", "password": "123", "confirmPassword": "456"})
check("08b validate bat buoc/email/mat khau khop",
      all(x in html for x in ["Vui lòng nhập họ và tên", "Email không hợp lệ", "Mật khẩu xác nhận không khớp"]), "")

# ---------- 9-11: login / logout ----------
usr = Client()
s, u, html, _ = usr.login(uname, "Test@123")
check("09 dang nhap USER (tai khoan moi) -> /home", u.endswith("/home") and "Xin chào" in html, u)
check("05c tieng Viet tu form POST luu dung (Người Kiểm Thử)", "Người Kiểm Thử" in html, "")
check("06b tai khoan dang ky co role USER (khong nhan ADMIN tu request)", "text-bg-primary mb-3\">USER" in html, "")
check("13 USER khong thay menu quan tri", "Trang quản trị" not in html, "")
bad = Client()
s, u, html, _ = bad.login("admin", "sai-mat-khau")
check("10 dang nhap sai hien thong bao", "?error" in u and "không đúng" in html, u)
s, u, html, _ = bad.login("phong.dq", "User@123")
check("10b tai khoan bi khoa bi tu choi", "?disabled" in u, u)
em = Client()
s, u, html, _ = em.login("user1@example.com", "User@123")
check("09b dang nhap bang email", u.endswith("/home"), u)

# ---------- 12-13: authorization ----------
s, u, html, _ = usr.get("/admin/categories/searchpaginated", follow=False)
check("13 USER bi chan /admin (403)", s == 403 and "không có quyền" in html, str(s))
s, u, html, _ = usr.post("/admin/categories/delete/1", {"_csrf": usr.csrf("/home")}, follow=False)
check("13b USER bi chan POST xoa Category o backend", s == 403, str(s))
s, u, html, _ = anon.get("/admin", follow=False)
check("13c chua dang nhap -> chuyen ve /login", s == 302 and "/login" in u, f"{s} {u}")

adm = Client()
s, u, html, _ = adm.login("admin", "Admin@123")
check("12 ADMIN dang nhap -> trang quan tri", u.endswith("/admin") and "Dashboard" in html, u)
check("04b SiteMesh admin decorator (sidebar)", "admin-sidebar" in html and "Quản lý Category" in html and "Quản lý User" in html, "")

# logout
t = usr.csrf("/home")
s, u, html, _ = usr.post("/logout", {"_csrf": t})
check("11 dang xuat -> /login?logout", "logout" in u and "đăng xuất thành công" in html, u)
s, u, html, _ = usr.get("/home", follow=False)
check("11b sau logout khong vao lai /home", s == 302 and "/login" in u, f"{s} {u}")

# ---------- 14, 16, 18-20: Category CRUD + search + paging ----------
s, u, html, _ = adm.get("/admin/categories/searchpaginated")
check("18 phan trang mac dinh size=3", html.count("<tr>") - 1 == 3 and "Trang <strong>1</strong> / <strong>4</strong>" in html, "")
s, u, html, _ = adm.get("/admin/categories/searchpaginated?size=5&page=2")
check("19 doi page size=5, trang 2", "Trang <strong>2</strong> / <strong>3</strong>" in html and 'selected value="5"' in html, "")
q = urllib.parse.quote("Máy")
s, u, html, _ = adm.get(f"/admin/categories/searchpaginated?name={q}&size=3")
check("16 tim kiem Category 'Máy' (3 ket qua)", "3 bản ghi" in html, "")
check("20 link phan trang giu tu khoa", "name=m%c3%a1y&size=3&page=1" in html.lower() and 'name="name" value="Máy"' in html, "")
s, u, html, _ = adm.get(f"/admin/categories/searchpaginated?name={q}&size=3&page=1")
s2, _, html2, _ = adm.get(f"/admin/categories/searchpaginated?name=khongtontai")
check("16b khong tim thay -> thong bao", "No Category" in html2, "")

t = adm.csrf("/admin/categories/add")
cname = "Danh mục Test " + uuid.uuid4().hex[:4]
png = bytes.fromhex("89504e470d0a1a0a0000000d4948445200000001000000010806000000"
                    "1f15c4890000000d49444154789c6360000002000154a24f5d0000000049454e44ae426082")
s, u, html, _ = adm.post_multipart("/admin/categories/save",
                                   {"_csrf": t, "name": cname, "description": "Mô tả thử", "status": "true", "images": ""},
                                   {"imageFile": ("a.png", "image/png", png)})
check("14a them Category (upload anh) thanh cong", "Thêm Category" in html and "thành công" in html, u)
s, u, html, _ = adm.get("/admin/categories/searchpaginated?name=" + urllib.parse.quote(cname))
m = re.search(r"/admin/categories/edit/(\d+)", html)
cid = m.group(1) if m else None
check("14b Category moi co trong DB (tim duoc theo ten tieng Viet)", cid is not None and cname in html, "")
img = re.search(r'src="(/uploads/[^"]+)"', html)
s3 = adm.get(img.group(1))[0] if img else 0
check("14c anh upload phuc vu tai /uploads", s3 == 200, str(s3))
t = adm.csrf("/admin/categories/add")
s, u, html, _ = adm.post_multipart("/admin/categories/save", {"_csrf": t, "name": "Laptop", "status": "true"}, {})
check("14d them trung ten -> bao loi", "Tên Category đã tồn tại" in html, "")
s, u, html, _ = adm.post_multipart("/admin/categories/save", {"_csrf": t, "name": "", "status": "true"}, {})
check("14e bo trong ten -> bao loi", "Vui lòng nhập tên Category" in html, "")
s, u, html, _ = adm.get(f"/admin/categories/edit/{cid}")
check("14f trang sua hien du lieu hien tai", cname in html and "Mô tả thử" in html, "")
s, u, html, _ = adm.post_multipart("/admin/categories/save",
                                   {"_csrf": adm.csrf("/admin/categories/add"), "id": cid, "name": cname + " Sửa",
                                    "description": "Đã sửa", "status": "false", "images": ""}, {})
check("14g cap nhat Category thanh cong", "Cập nhật Category" in html, "")
s, u, html, _ = adm.get(f"/admin/categories/edit/{cid}")
check("14h du lieu da cap nhat, giu anh cu", cname + " Sửa" in html and "Đã sửa" in html and "/uploads/" in html, "")
s, u, html, _ = adm.post(f"/admin/categories/delete/{cid}", {"_csrf": adm.csrf("/admin/categories/add"), "name": "Test", "page": "1", "size": "5"})
check("14i xoa Category + giu tu khoa/size khi quay lai", "Đã xóa Category" in html and "name=Test" in u and "size=5" in u, u)
s, u, html, _ = adm.post("/admin/categories/delete/999999", {"_csrf": adm.csrf("/admin/categories/add")})
check("14j xoa ID khong ton tai -> thong bao", "không tồn tại Category có ID = 999999" in html, "")
s, u, html, _ = adm.get("/admin/categories/edit/999999")
check("14k sua ID khong ton tai -> thong bao", "Không tìm thấy Category" in html, "")

# ---------- 15, 17: User CRUD + search ----------
s, u, html, _ = adm.get("/admin/users/searchpaginated?keyword=" + urllib.parse.quote("Nguyễn"))
check("17 tim User theo ho ten 'Nguyễn'", "user1" in html and "admin@" not in html, "")
s, u, html, _ = adm.get("/admin/users/searchpaginated?keyword=example.com&size=3&page=2")
check("17b tim theo email + phan trang giu keyword", "keyword=example.com" in html and "Trang <strong>2</strong>" in html, "")
newu = "nv" + uuid.uuid4().hex[:5]
t = adm.csrf("/admin/users/add")
s, u, html, _ = adm.post("/admin/users/save", {"_csrf": t, "fullName": "Nhân Viên Mới", "username": newu,
                                               "email": newu + "@example.com", "password": "Abc@123",
                                               "confirmPassword": "Abc@123", "roleName": "ADMIN", "enabled": "true", "_enabled": "on"})
check("15a them User (role ADMIN) thanh cong", "Thêm tài khoản" in html and "thành công" in html, "")
s, u, html, _ = adm.post("/admin/users/save", {"_csrf": t, "fullName": "A", "username": "admin", "email": "x@example.com",
                                               "password": "Abc@123", "confirmPassword": "Abc@123", "roleName": "USER", "_enabled": "on"})
check("15b them User trung username -> loi", "Tên đăng nhập đã tồn tại" in html, "")
s, u, html, _ = adm.get("/admin/users/searchpaginated?keyword=" + newu)
uid = re.search(r"/admin/users/edit/(\d+)", html).group(1)
s, u, html, _ = adm.post("/admin/users/save", {"_csrf": t, "id": uid, "fullName": "Nhân Viên Đã Sửa", "username": newu,
                                               "email": newu + "@example.com", "password": "", "confirmPassword": "",
                                               "roleName": "USER", "enabled": "true", "_enabled": "on"})
check("15c sua User (doi role, de trong mat khau)", "Cập nhật tài khoản" in html, "")
c2 = Client()
s, u, html, _ = c2.login(newu, "Abc@123")
check("15d mat khau cu van dung sau khi sua + role moi la USER", u.endswith("/home"), u)
s, u, html, _ = adm.post(f"/admin/users/delete/{uid}", {"_csrf": t})
check("15e xoa User thanh cong", "Đã xóa tài khoản" in html, "")
s, u, html, _ = adm.get("/admin/users/searchpaginated?keyword=admin")
aid = re.search(r"/admin/users/edit/(\d+)\"[^>]*>[^<]*<i class=\"bi bi-pencil\"></i> Sửa</a>\s*<button", html)
s, u, html, _ = adm.post("/admin/users/delete/1", {"_csrf": t})
check("15f ADMIN khong tu xoa chinh minh", "không thể tự xóa" in html, "")
s, u, html, _ = adm.post("/admin/users/save", {"_csrf": t, "id": "1", "fullName": "Quản trị viên", "username": "admin",
                                               "email": "admin@example.com", "roleName": "USER", "enabled": "true", "_enabled": "on"})
check("15g ADMIN khong tu ha quyen", "không thể tự hạ quyền" in html, "")
s, u, html, _ = adm.post("/admin/users/delete/999999", {"_csrf": t})
check("15h xoa User ID khong ton tai", "Không tìm thấy tài khoản có ID = 999999" in html, "")

# Profile: USER cannot escalate role
c3 = Client()
c3.login("user2", "User@123")
s, u, html, _ = c3.post("/profile", {"_csrf": c3.csrf("/profile"), "fullName": "Lê Thị Bình", "roleName": "ADMIN"})
s, u, html, _ = c3.get("/admin", follow=False)
check("USER khong tu nang quyen qua /profile", s == 403, str(s))

# =====================================================================
# Bổ sung: tài nguyên tĩnh, quét toàn bộ trang, phân trang biên, quyền backend, BCrypt
# =====================================================================
import subprocess


def page_info(html):
    sel = re.search(r'<option selected value="(\d+)"', html)
    pg = re.search(r'Trang <strong>(\d+)</strong> / <strong>(\d+)</strong>', html)
    return (sel.group(1) if sel else None), (f"{pg.group(1)}/{pg.group(2)}" if pg else None)


def healthy(s, html):
    return s == 200 and "Exception" not in html and "Lỗi 500" not in html and "Whitelabel" not in html


# ---------- Tài nguyên tĩnh ----------
for path, ctype in [("/static/css/app.css", "text/css"), ("/static/js/app.js", "javascript"),
                    ("/static/images/categories/laptop.svg", "image/svg")]:
    s, u, body, h = anon.get(path)
    check(f"S1 tai nguyen tinh {path}", s == 200 and ctype in h.get("Content-Type", ""), f"{s} {h.get('Content-Type')}")

# ---------- Quét toàn bộ trang theo vai trò (không 404/500) ----------
for path in ["/", "/login", "/register"]:
    s, u, html, _ = anon.get(path)
    check(f"S2 khach truy cap {path}", healthy(s, html), str(s))
c4 = Client()
c4.login("user1", "User@123")
for path in ["/", "/home", "/categories", "/profile"]:
    s, u, html, _ = c4.get(path)
    check(f"S3 USER truy cap {path} (layout web)", healthy(s, html) and "navbar-web" in html and "admin-sidebar" not in html, str(s))
for path in ["/admin", "/admin/categories/searchpaginated", "/admin/categories/add", "/admin/categories/edit/1",
             "/admin/users/searchpaginated", "/admin/users/add", "/admin/users/edit/1"]:
    s, u, html, _ = adm.get(path)
    check(f"S4 ADMIN truy cap {path} (layout admin)", healthy(s, html) and "admin-sidebar" in html and "navbar-web" not in html, str(s))
s, u, html, _ = anon.get("/khong-ton-tai", follow=False)
check("S5a khach vao URL khong ton tai -> chuyen ve /login", s == 302 and "/login" in u, f"{s} {u}")
s, u, html, _ = c4.get("/khong-ton-tai")
check("S5b da dang nhap: URL khong ton tai -> trang 404 tieng Viet", s == 404 and "Không tìm thấy trang" in html, str(s))
s, u, html, _ = adm.get("/admin/categories/edit/abc")
check("S6 ID sai kieu -> trang loi 400 (khong 500)", s == 400 and "Yêu cầu không hợp lệ" in html, str(s))

# ---------- Phân trang: giá trị biên ----------
L = "/admin/categories/searchpaginated"
s, u, html, _ = adm.get(L + "?size=7")
check("P1 size=7 (khong hop le) -> dung mac dinh 3", healthy(s, html) and page_info(html)[0] == "3", str(page_info(html)))
s, u, html, _ = adm.get(L + "?size=100000")
check("P2 size=100000 -> dung mac dinh 3", healthy(s, html) and page_info(html)[0] == "3", str(page_info(html)))
for sz in ["3", "5", "10", "15", "20"]:
    s, u, html, _ = adm.get(L + "?size=" + sz)
    if page_info(html)[0] != sz:
        break
check("P3 size 3/5/10/15/20 deu duoc chap nhan", page_info(html)[0] == sz == "20", str(page_info(html)))
s, u, html, _ = adm.get(L + "?name=" + urllib.parse.quote("Máy") + "&size=abc&page=1")
check("P4 size=abc -> khong loi, giu tu khoa", healthy(s, html) and 'value="Máy"' in html and "size=" not in u.split("?")[1], u)
s, u, html, _ = adm.get(L + "?name=" + urllib.parse.quote("Máy") + "&size=5&page=abc")
check("P5 page=abc -> khong loi, giu tu khoa + size", healthy(s, html) and 'value="Máy"' in html and page_info(html)[0] == "5", u)
s, u, html, _ = adm.get(L + "?page=99999999999")
check("P6 page tran so nguyen -> khong loi, trang 1", healthy(s, html) and page_info(html)[1] == "1/4", str(page_info(html)))
for p in ["0", "-5"]:
    s, u, html, _ = adm.get(L + "?page=" + p)
    check(f"P7 page={p} -> trang 1", healthy(s, html) and page_info(html)[1] == "1/4", str(page_info(html)))
s, u, html, _ = adm.get(L + "?page=999")
check("P8 page=999 -> trang cuoi 4/4 co du lieu", healthy(s, html) and page_info(html)[1] == "4/4" and "No Category" not in html, str(page_info(html)))
s, u, html, _ = adm.get(L + "?name=khongcogi&page=4")
check("P9 tim khong co ket qua + page=4 -> thong bao, khong loi", healthy(s, html) and "No Category" in html, str(page_info(html)))
s, u, html, _ = adm.get(L + "?name=" + urllib.parse.quote("Máy") + "&size=3")
check("P10 form doi page size giu tu khoa (input an name)", 'name="name" value="Máy"' in html, "")
s, u, html, _ = adm.get("/admin/users/searchpaginated?size=7&page=abc")
check("P11 User: size/page sai -> khong loi", healthy(s, html) and page_info(html)[0] in ("5",), str(page_info(html)))
s, u, html, _ = adm.get("/admin/users/searchpaginated?keyword=khongcogi&page=9")
check("P12 User: tim khong co ket qua -> thong bao", healthy(s, html) and "Không tìm thấy tài khoản" in html, "")
s, u, html, _ = c4.get("/categories?page=99")
check("P13 /categories page=99 -> trang cuoi co du lieu", healthy(s, html) and "Không tìm thấy danh mục" not in html and "Trang 4 / 4" in html, "")
s, u, html, _ = c4.get("/categories?size=abc")
check("P14 /categories size=abc -> khong loi", healthy(s, html), str(s))

# ---------- USER gọi trực tiếp URL thêm/sửa/xóa (backend chặn) ----------
tok = c4.csrf("/home")
for method, path, data in [("GET", "/admin/categories/add", None), ("GET", "/admin/categories/edit/1", None),
                           ("POST", "/admin/categories/save", {"name": "Hack", "status": "true"}),
                           ("POST", "/admin/categories/delete/1", {}),
                           ("GET", "/admin/users/add", None), ("GET", "/admin/users/edit/1", None),
                           ("POST", "/admin/users/save", {"id": "3", "fullName": "X", "username": "user1",
                                                          "email": "user1@example.com", "roleName": "ADMIN", "enabled": "true"}),
                           ("POST", "/admin/users/delete/2", {})]:
    if method == "GET":
        s = c4.get(path, follow=False)[0]
    else:
        d = dict(data); d["_csrf"] = tok
        s = c4.post(path, d, follow=False)[0]
    check(f"R1 USER {method} {path} -> 403", s == 403, str(s))
s, u, html, _ = adm.get("/admin/categories/searchpaginated?name=Hack")
check("R2 du lieu khong bi thay doi boi USER (khong co 'Hack')", "No Category" in html, "")
s, u, html, _ = adm.get("/admin/users/searchpaginated?keyword=manager")
check("R3 tai khoan 'manager' van con, user1 van la USER", "manager@example.com" in html, "")
s, u, html, _ = c4.get("/admin", follow=False)
check("R4 user1 van khong co quyen ADMIN", s == 403, str(s))
s, u, html, _ = anon.post("/admin/categories/delete/1", {"_csrf": "x"}, follow=False)
check("R5 POST thieu/sai CSRF bi tu choi", s in (302, 403), str(s))

# ---------- BCrypt trong database ----------
try:
    out = subprocess.run(["sqlcmd", "-S", r"localhost\SQLEXPRESS", "-E", "-d", "SpringBootJspManagement", "-W", "-h", "-1",
                          "-Q", f"SET NOCOUNT ON; SELECT password FROM users WHERE username='{uname}'"],
                         capture_output=True, text=True, timeout=30).stdout.strip()
    check("B1 mat khau dang ky luu dang BCrypt ($2a$10$...)", out.startswith("$2a$10$") and "Test@123" not in out, out[:20])
except (FileNotFoundError, subprocess.TimeoutExpired):
    print("SKIP B1 (khong co sqlcmd de doc database)")

# ---------- Dọn dẹp: ADMIN xóa tài khoản test vừa đăng ký ----------
s, u, html, _ = adm.get("/admin/users/searchpaginated?keyword=" + uname)
m = re.search(r"/admin/users/edit/(\d+)", html)
if m:
    s, u, html, _ = adm.post(f"/admin/users/delete/{m.group(1)}", {"_csrf": adm.csrf("/admin/users/add")})
    check("C1 don dep tai khoan test", "Đã xóa tài khoản" in html, "")

print()
fails = [n for n, ok in results if not ok]
print(f"{len(results) - len(fails)}/{len(results)} passed")
sys.exit(1 if fails else 0)
