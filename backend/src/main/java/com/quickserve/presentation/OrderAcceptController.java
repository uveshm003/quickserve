package com.quickserve.presentation;

import com.quickserve.application.dto.OrderAcceptRequest;
import com.quickserve.application.dto.OrderAcceptResponse;
import com.quickserve.application.usecase.OrderAcceptUseCase;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/v1/partners/jobs")
public class OrderAcceptController {

    private final OrderAcceptUseCase orderAcceptUseCase;

    public OrderAcceptController(OrderAcceptUseCase orderAcceptUseCase) {
        this.orderAcceptUseCase = orderAcceptUseCase;
    }

    @PostMapping("/respond")
    public ResponseEntity<OrderAcceptResponse> respondToJob(
            @RequestBody OrderAcceptRequest request
    ) {
        OrderAcceptResponse response =
                orderAcceptUseCase.execute(request);

        return ResponseEntity.ok(response);
    }
}