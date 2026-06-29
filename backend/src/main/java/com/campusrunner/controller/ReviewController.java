package com.campusrunner.controller;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.campusrunner.common.Result;
import com.campusrunner.entity.Order;
import com.campusrunner.entity.Review;
import com.campusrunner.mapper.ReviewMapper;
import com.campusrunner.service.OrderService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import javax.servlet.http.HttpServletRequest;
import java.time.LocalDateTime;
import java.util.List;

/** 评价接口 */
@RestController
@RequestMapping("/api/reviews")
@RequiredArgsConstructor
public class ReviewController {

    private final ReviewMapper reviewMapper;
    private final OrderService orderService;

    /** 提交评价 */
    @PostMapping
    public Result<Void> submit(@RequestBody Review review, HttpServletRequest request) {
        Long userId = (Long) request.getAttribute("userId");
        review.setUserId(userId);
        review.setCreateTime(LocalDateTime.now());

        Order order = orderService.getById(review.getOrderId());
        if (order == null || order.getStatus() != 4) {
            return Result.error("订单未完成，不能评价");
        }
        review.setOrderNo(order.getOrderNo());
        review.setRunnerId(order.getRunnerId());

        reviewMapper.insert(review);

        // 更新订单评分
        order.setRating(review.getRating());
        orderService.updateById(order);
        return Result.success();
    }

    /** 跑腿员的评价列表 */
    @GetMapping("/runner/{runnerId}")
    public Result<List<Review>> runnerReviews(@PathVariable Long runnerId) {
        return Result.success(reviewMapper.selectList(
                new LambdaQueryWrapper<Review>()
                        .eq(Review::getRunnerId, runnerId)
                        .orderByDesc(Review::getCreateTime)));
    }
}
