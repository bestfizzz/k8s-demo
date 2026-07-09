# Demo Triển khai và Khả năng Phục hồi của Kubernetes

Tài liệu này hướng dẫn chi tiết toàn bộ vòng đời của một hệ thống Kubernetes, từ bước thiết lập và triển khai ban đầu cho đến việc quan sát khả năng chịu lỗi và thực hiện các bản cập nhật.

## Giai đoạn 1: Thiết lập và Cấu hình Môi trường

Trước khi triển khai bất kỳ ứng dụng nào, đầu tiên chúng ta cần thiết lập môi trường cụm (cluster) Kubernetes và định nghĩa trạng thái mong muốn trong file cấu hình.

### 1. Thiết lập Cụm (Cluster Setup)
Đầu tiên, chúng ta khởi tạo và kiểm tra cấu hình cụm Kubernetes để đảm bảo tất cả các node (nút mạng) đã sẵn sàng tiếp nhận khối lượng công việc.
![Setup](images/setup.png)

### 2. Xem xét File Deployment
Tiếp theo, chúng ta xem xét file YAML định nghĩa Deployment của ứng dụng. File này chứa các thông số kỹ thuật cho các pod, số lượng bản sao (replicas), và image của container.
![Deployment file](images/deployment%20file.png)

---

## Giai đoạn 2: Triển khai Ứng dụng và Truy cập

Khi cấu hình đã sẵn sàng, chúng ta có thể triển khai ứng dụng và mở (expose) nó ra để có thể truy cập được.

### 3. Áp dụng Deployment
Chúng ta áp dụng file deployment vào cụm, yêu cầu Kubernetes khởi chạy các pod đầu tiên.
![Apply deployment](images/apply%20deployment.png)

### 4. Kiểm tra cục bộ qua Port-Forward
Để nhanh chóng xác minh rằng ứng dụng đang chạy bình thường bên trong cụm, chúng ta sử dụng tính năng port-forwarding (chuyển tiếp cổng) để truy cập nó từ máy cục bộ.
![Expose port-forward](images/expose%20portforward.png)

### 5. Mở ra ngoài qua NodePort
Để cho phép mạng diện rộng truy cập vào hệ thống, chúng ta mở deployment này thông qua một service dạng NodePort. 
![Expose node port](images/expose%20node%20port.png)
![NodePort expose](images/nodeport%20expose.png)

---

## Giai đoạn 3: Mở rộng (Scaling) và Ràng buộc Cấu trúc Mạng (Topology)

Một tính năng chính của Kubernetes là khả năng quản lý và phân bổ đồng đều khối lượng công việc trên nhiều node khác nhau.

### 6. Mở rộng Ứng dụng
Chúng ta tăng quy mô (scale up) deployment của mình. Để đảm bảo tính sẵn sàng cao (high availability), chúng ta kích hoạt Pod Topology Spread Constraints (Ràng buộc phân bổ cấu trúc Pod), buộc bộ lập lịch (scheduler) phải phân phối các bản sao mới một cách đồng đều trên các node hiện có.
![Scale to trigger Pod Topology Spread Constraints](images/scale%20to%20trigger%20Pod%20Topology%20Spread%20Constraints.png)

---

## Giai đoạn 4: Khả năng Chịu lỗi và Thu hồi (Eviction) Pod

Điều gì sẽ xảy ra khi một node gặp sự cố? Trong giai đoạn này, chúng ta sẽ giả lập một sự cố mất điện để quan sát khả năng tự phục hồi của Kubernetes.

### 7. Giả lập Lỗi Node
Chúng ta giả lập một sự cố bằng cách tắt Node 2 (Shutdown node 2).
![Shutdown node 2](images/shutdown%20node%202.png)

### 8. Di chuyển Pod (Thu hồi)
Kubernetes sẽ đợi một khoảng thời gian chờ mặc định (thường là 5 phút / 300 giây) trước khi tuyên bố node đó đã "chết". Sau 300 giây, các pod trên node bị lỗi sẽ bị thu hồi (evict) và được lập lịch lại (di chuyển) sang Node 1 đang hoạt động bình thường.
![Pod migrates to node 1 after 300s](images/pod%20migrate%20node1%20after%20300s.png)

### 9. Quan sát Hành vi Cân bằng lại
Khi Node 2 hoạt động trở lại, chúng ta sẽ thấy rằng Kubernetes không tự động thu hồi các pod đang chạy để cân bằng lại cụm. Các pod đã di chuyển sẽ tiếp tục ở lại Node 1 cho đến khi có một đợt triển khai mới hoặc có sự can thiệp thủ công.
![Pod does not auto migrate back](images/pod%20doesnt%20auto%20migrate%20back.png)

---

## Giai đoạn 5: Cập nhật Ứng dụng

Cuối cùng, chúng ta sẽ xem cách triển khai một phiên bản mới của ứng dụng mà không gây ra thời gian ngừng hoạt động (downtime).

### 10. Cập nhật Deployment
Chúng ta tiến hành cập nhật image của deployment (ví dụ: sửa đổi thông qua lệnh `kubectl set image` hoặc áp dụng một file YAML mới) để phát hành phiên bản mới.
![Update deployment](images/Update%20deployment.png)

### 11. Xác minh Bản cập nhật
Sau khi quá trình phát hành hoàn tất, chúng ta kiểm tra lại các thay đổi để chứng minh rằng bản cập nhật đã thành công.
![Update proof](images/Update%20proof.png)