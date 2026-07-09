# Demo Triển khai và Khả năng Phục hồi của Kubernetes

Tài liệu này hướng dẫn chi tiết toàn bộ vòng đời của một hệ thống Kubernetes, từ bước thiết lập và triển khai ban đầu cho đến việc quan sát khả năng chịu lỗi và thực hiện các bản cập nhật.

## Giai đoạn 1: Thiết lập và Cấu hình Môi trường

Trước khi triển khai bất kỳ ứng dụng nào, chúng ta cần thiết lập môi trường cụm (cluster) Kubernetes. Giai đoạn này đảm bảo rằng tất cả các nút (node) đã sẵn sàng và chúng ta đã chuẩn bị file cấu hình định nghĩa trạng thái mong muốn của ứng dụng.

### 1. Thiết lập Cụm (Cluster Setup)
Đầu tiên, chúng ta khởi tạo và kiểm tra cấu hình cụm Kubernetes để đảm bảo tất cả các node (nút mạng) đã sẵn sàng tiếp nhận khối lượng công việc.
![Setup](images/setup.png)

### 2. Xem xét File Deployment
Tiếp theo, chúng ta xem xét file YAML định nghĩa Deployment của ứng dụng. File này chứa các thông số kỹ thuật cho các pod, số lượng bản sao (replicas), và image của container.
![Deployment file](images/deployment%20file.png)

---

## Giai đoạn 2: Triển khai Ứng dụng và Truy cập

Sau khi môi trường đã được chuẩn bị, chúng ta bây giờ triển khai ứng dụng vào cụm. Giai đoạn này bao gồm việc khởi chạy các pod, xác minh hoạt động bên trong cụm, và cuối cùng mở (expose) ứng dụng để có thể truy cập từ bên ngoài.

### 3. Áp dụng Deployment
Chúng ta áp dụng file deployment vào cụm, yêu cầu Kubernetes khởi chạy các pod đầu tiên.
![Apply deployment](images/apply%20deployment.png)

### 4. Kiểm tra cục bộ qua Port-Forward
Để nhanh chóng xác minh rằng ứng dụng đang chạy bình thường bên trong cụm, chúng ta sử dụng tính năng port-forwarding (chuyển tiếp cổng) để truy cập nó từ máy cục bộ.
![Portforward](images/portforwardcommand.png)
![Browser portforward](images/expose%20node%20port.png)

### 5. Mở ra ngoài qua NodePort
Để cho phép mạng diện rộng truy cập vào hệ thống, chúng ta mở deployment này thông qua một service dạng NodePort. 
![NodePort expose](images/nodeport%20expose.png)
![Browser node port](images/expose%20portforward.png)

---

## Giai đoạn 4: Khả năng Chịu lỗi và Thu hồi (Eviction) Pod

Một trong những ưu điểm lớn nhất của Kubernetes là khả năng tự phục hồi từ các sự cố. Giai đoạn này minh họa cách Kubernetes xử lý các tình huống khi một node gặp sự cố: các pod bị ảnh hưởng sẽ tự động được di chuyển đến các node khác để duy trì tính liên tục của dịch vụ.

### 7. Giả lập Lỗi Node
Chúng ta giả lập một sự cố bằng cách tắt Node 2 (Shutdown node 2).
![Shutdown node 2](images/shutdown%20node%202.png)

### 8. Di chuyển Pod (Thu hồi)
Kubernetes sẽ đợi một khoảng thời gian chờ mặc định (thường là 5 phút / 300 giây) trước khi tuyên bố node đó đã "chết". Sau 300 giây, các pod trên node bị lỗi sẽ bị thu hồi (evict) và được lập lịch lại (di chuyển) sang Node 1 đang hoạt động bình thường.
![Pod migrate node1 after 300s](images/pod%20migrate%20node1%20after%20300s.png)

### 9. Quan sát Hành vi Cân bằng lại
Khi Node 2 hoạt động trở lại, chúng ta sẽ thấy rằng Kubernetes không tự động thu hồi các pod đang chạy để cân bằng lại cụm. Các pod đã di chuyển sẽ tiếp tục ở lại Node 1 cho đến khi có một đợt triển khai mới hoặc có sự can thiệp thủ công.
![Pod does not auto migrate back](images/pod%20doesnt%20auto%20migrate%20back.png)
scale up roi up lai 
![Scale to trigger Pod Topology Spread Constraints](images/scale%20to%20trigger%20Pod%20Topology%20Spread%20Constraints.png)
---

## Giai đoạn 5: Cập nhật Ứng dụng

Cuối cùng, chúng ta hoàn thành vòng đời với cập nhật ứng dụng. Kubernetes hỗ trợ cập nhật mượt mà (rolling updates) cho phép triển khai phiên bản mới mà không gây gián đoạn dịch vụ. Giai đoạn này minh họa cách quản lý các bản cập nhật mà vẫn duy trì khả năng sẵn sàng cao.

### 10. Cập nhật Deployment
Chúng ta tiến hành cập nhật image của deployment (ví dụ: sửa đổi thông qua lệnh `kubectl set image` hoặc áp dụng một file YAML mới) để phát hành phiên bản mới.
![Update deployment](images/Update%20deployment.png)

### 11. Xác minh Bản cập nhật
Sau khi quá trình phát hành hoàn tất, chúng ta kiểm tra lại các thay đổi để chứng minh rằng bản cập nhật đã thành công.
![Update proof](images/Update%20proof.png)