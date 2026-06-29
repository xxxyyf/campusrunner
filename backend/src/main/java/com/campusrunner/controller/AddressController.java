package com.campusrunner.controller;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.campusrunner.common.Result;
import com.campusrunner.entity.Address;
import com.campusrunner.mapper.AddressMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import javax.servlet.http.HttpServletRequest;
import java.util.List;

/** 地址管理接口 */
@RestController
@RequestMapping("/api/addresses")
@RequiredArgsConstructor
public class AddressController {

    private final AddressMapper addressMapper;

    @GetMapping
    public Result<List<Address>> list(HttpServletRequest request) {
        Long userId = (Long) request.getAttribute("userId");
        return Result.success(addressMapper.selectList(
                new LambdaQueryWrapper<Address>().eq(Address::getUserId, userId)));
    }

    @PostMapping
    public Result<Void> add(@RequestBody Address address, HttpServletRequest request) {
        Long userId = (Long) request.getAttribute("userId");
        address.setUserId(userId);
        if (address.getIsDefault() != null && address.getIsDefault() == 1) {
            // 取消其他默认地址
            Address update = new Address();
            update.setIsDefault(0);
            addressMapper.update(update, new LambdaQueryWrapper<Address>()
                    .eq(Address::getUserId, userId));
        }
        addressMapper.insert(address);
        return Result.success();
    }

    @PutMapping("/{id}")
    public Result<Void> update(@PathVariable Long id, @RequestBody Address address, HttpServletRequest request) {
        Long userId = (Long) request.getAttribute("userId");
        address.setId(id);
        address.setUserId(userId);
        if (address.getIsDefault() != null && address.getIsDefault() == 1) {
            Address update = new Address();
            update.setIsDefault(0);
            addressMapper.update(update, new LambdaQueryWrapper<Address>()
                    .eq(Address::getUserId, userId).ne(Address::getId, id));
        }
        addressMapper.updateById(address);
        return Result.success();
    }

    @DeleteMapping("/{id}")
    public Result<Void> delete(@PathVariable Long id) {
        addressMapper.deleteById(id);
        return Result.success();
    }
}
