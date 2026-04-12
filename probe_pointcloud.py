import math
import struct

import rclpy
from rclpy.qos import qos_profile_sensor_data
from sensor_msgs.msg import Image, PointCloud2


state: dict[str, object | None] = {"pc": None, "depth": None}


def pc_cb(msg: PointCloud2) -> None:
    if state["pc"] is None:
        state["pc"] = msg


def depth_cb(msg: Image) -> None:
    if state["depth"] is None:
        state["depth"] = msg


def main() -> None:
    rclpy.init()
    node = rclpy.create_node("astra_probe")
    node.create_subscription(
        PointCloud2, "/camera/depth/points", pc_cb, qos_profile_sensor_data
    )
    node.create_subscription(
        Image, "/camera/depth/image_raw", depth_cb, qos_profile_sensor_data
    )

    for _ in range(100):
        rclpy.spin_once(node, timeout_sec=0.2)
        if state["pc"] is not None and state["depth"] is not None:
            break

    result: dict[str, object] = {}

    pointcloud = state["pc"]
    if pointcloud is None:
        result["pointcloud_received"] = False
    else:
        assert isinstance(pointcloud, PointCloud2)
        result["pointcloud_received"] = True
        result["pc_width"] = pointcloud.width
        result["pc_height"] = pointcloud.height
        fields = {field.name: field.offset for field in pointcloud.fields}
        finite = 0
        samples: list[tuple[float, float, float]] = []
        step = pointcloud.point_step
        data = bytes(pointcloud.data)
        limit = min(len(data) // step, 5000)
        for index in range(limit):
            base = index * step
            x = struct.unpack_from("<f", data, base + fields["x"])[0]
            y = struct.unpack_from("<f", data, base + fields["y"])[0]
            z = struct.unpack_from("<f", data, base + fields["z"])[0]
            if math.isfinite(x) and math.isfinite(y) and math.isfinite(z):
                finite += 1
                if len(samples) < 10:
                    samples.append((round(x, 4), round(y, 4), round(z, 4)))
        result["finite_points_in_first5000"] = finite
        result["point_samples"] = samples

    depth = state["depth"]
    if depth is None:
        result["depth_received"] = False
    else:
        assert isinstance(depth, Image)
        result["depth_received"] = True
        result["depth_width"] = depth.width
        result["depth_height"] = depth.height
        raw = bytes(depth.data)
        sample_len = min(len(raw) // 2, 10000)
        values = struct.unpack("<" + "H" * sample_len, raw[: sample_len * 2])
        nonzero = [value for value in values if value > 0]
        result["depth_nonzero_in_sample"] = len(nonzero)
        result["depth_min_nonzero"] = min(nonzero) if nonzero else None
        result["depth_max_nonzero"] = max(nonzero) if nonzero else None

    print(result)
    node.destroy_node()
    rclpy.shutdown()


if __name__ == "__main__":
    main()
