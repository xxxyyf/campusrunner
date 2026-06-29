package com.campusrunner.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.campusrunner.entity.Order;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Select;
import java.util.List;

@Mapper
public interface OrderMapper extends BaseMapper<Order> {

    @Select("SELECT * FROM orders WHERE status = 0 AND create_time < DATE_SUB(NOW(), INTERVAL 10 MINUTE)")
    List<Order> findTimeoutPendingOrders();

    @Select("SELECT COUNT(*) FROM orders WHERE DATE(create_time) = CURDATE()")
    Integer countTodayOrders();

    @Select("SELECT COUNT(*) FROM orders WHERE DATE(create_time) = CURDATE() AND status = 4")
    Integer countTodayCompletedOrders();
}
