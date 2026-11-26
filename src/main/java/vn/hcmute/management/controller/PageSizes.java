package vn.hcmute.management.controller;

import java.util.List;

/** Các lựa chọn số bản ghi mỗi trang: 3, 5, 10, 15, 20. */
final class PageSizes {

    static final List<Integer> OPTIONS = List.of(3, 5, 10, 15, 20);

    private PageSizes() {
    }

    /** Chặn size tùy ý trên URL (vd size=100000) để không tải quá nhiều bản ghi. */
    static int normalize(int size) {
        if (OPTIONS.contains(size)) {
            return size;
        }
        return size < 3 ? 3 : Math.min(size, 20);
    }
}
