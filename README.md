# Nhật ký mình

Web app viết nhật ký online cho Gen Z, một file HTML duy nhất (`index.html`), không cần bước build.
Dữ liệu và tài khoản lưu trên Supabase. Web chạy được trên GitHub Pages.

## Có gì trong thư mục này

| File | Việc của nó |
|---|---|
| `index.html` | Toàn bộ web app (giao diện, đăng nhập, nhật ký, bảng quản trị) |
| `supabase-setup.sql` | Tạo bảng, bảo mật theo dòng (RLS) và hàm kiểm tra admin trên Supabase |
| `README.md` | Tài liệu này |

## Cài đặt từ đầu

1. Tạo dự án miễn phí tại https://supabase.com.
2. Vào **Authentication > Providers > Email** và **tắt "Confirm email"**. Nếu không tắt, người dùng sẽ không đăng ký được vì app đăng nhập bằng tên đăng nhập, không dùng email thật.
3. Vào **SQL Editor**, dán toàn bộ `supabase-setup.sql` rồi bấm **Run**.
4. Vào **Project Settings > API**, chép **Project URL** và khoá **anon public**. Mở `index.html`, tìm dòng `const CFG={url:"",key:""};` ở đầu phần script rồi điền vào.
5. Đưa `index.html` lên một repo GitHub, bật **Settings > Pages** (nhánh `main`, thư mục gốc).
6. Mở link, tự đăng ký tài khoản của chủ dự án.
7. Quay lại SQL Editor, chạy dòng cuối trong `supabase-setup.sql` (đã được chú thích), thay tên đăng nhập bằng tên bạn vừa đăng ký. Tài khoản đó thành admin và thấy nút 🛡️ ở đầu trang.

## Cách hoạt động

- Khi `CFG` còn trống, app chạy **chế độ xem thử**: không có đăng nhập, nhật ký chỉ lưu trong trình duyệt (localStorage). Dùng để xem giao diện.
- Khi `CFG` đã điền, app hiện màn hình đăng nhập và lưu nhật ký lên Supabase.
- Tên đăng nhập được đổi thành email nội bộ dạng `ten@nhatky.app` (hàm `mail()`), nên **chưa có chức năng quên mật khẩu**.
- Phiên đăng nhập do thư viện `supabase-js` giữ trong trình duyệt và tự gia hạn. Người dùng chỉ phải đăng nhập lại sau khi bấm đăng xuất (đăng xuất chỉ thoát thiết bị hiện tại).
- Lớp dữ liệu nằm ở đối tượng `DB` (các hàm `list`, `add`, `upd`, `del`). Muốn đổi sang máy chủ khác, chỉ cần viết lại đối tượng này và phần đăng nhập.
- Thư viện `supabase-js` tải từ jsDelivr, ghim phiên bản `2.45.4`. Trang có thẻ meta Content-Security-Policy giới hạn nguồn script và kết nối (chỉ jsDelivr và `*.supabase.co`). Nếu đổi sang máy chủ khác, nhớ sửa thẻ này.

## Bảo mật (đọc kỹ trước khi sửa)

- Khoá `anon public` được phép công khai trên GitHub. **Không bao giờ** đưa khoá `service_role` vào `index.html` hay vào repo.
- Lớp bảo vệ thật sự là **RLS** trong `supabase-setup.sql`: mỗi người chỉ đọc, sửa, xoá nhật ký của mình. Admin được xem toàn bộ và xoá, nhưng không sửa nội dung của người khác. Không bỏ RLS khi chỉnh sửa.
- Bảng `admins` không có policy nào, nên không ai thêm admin được qua web. Chỉ thêm bằng SQL Editor.
- Mọi nội dung người dùng nhập đều được escape (hàm `esc`) trước khi chèn vào trang. Giữ nguyên khi thêm tính năng mới.
- Quản trị viên xem được toàn bộ nhật ký. Màn hình đăng ký hiện không còn dòng thông báo điều này, nên hãy cân nhắc nói rõ với người dùng ở nơi khác.
- Mục "Xuất nhật ký" tạo file Word (.docx) ngay trong trình duyệt, và PDF qua hộp thoại in ("Lưu thành PDF"). Không cần thư viện hay máy chủ ngoài.

## Giới hạn hiện tại và ý tưởng làm tiếp

- Chưa có quên mật khẩu, đổi mật khẩu, xoá tài khoản (hiện xoá tài khoản làm trong Supabase Dashboard).
- Admin chưa xoá được cả người dùng, chưa có phân trang (đang lấy tối đa 2000 trang mới nhất).
- Chưa có ảnh đính kèm, khoá PIN, nhắc nhở viết nhật ký, xuất nhật ký ra PDF.
- Chưa thử với dự án Supabase thật. Luồng đăng ký, đăng nhập, lưu và bảng admin đã được kiểm tra bằng máy chủ mô phỏng. Sau bước 6 hãy đăng ký thử một tài khoản và xem Console của trình duyệt nếu có lỗi.
