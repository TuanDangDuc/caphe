package com.caphe.seeder;

import com.caphe.entity.BangBaremKett;
import com.caphe.repository.BangBaremKettRepository;
import java.math.BigDecimal;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.CommandLineRunner;
import org.springframework.context.annotation.Profile;
import org.springframework.core.annotation.Order;
import org.springframework.stereotype.Component;

@Component
@Profile("dev")
@Order(3)
@RequiredArgsConstructor
@Slf4j
public class TransactionDataSeeder implements CommandLineRunner {

    private final BangBaremKettRepository baremRepository;

    @Override
    public void run(String... args) {
        if (baremRepository.count() == 0) {
            // Seed standard Kett II barem reference table (15.0% to 25.0%)
            for (int intPart = 15; intPart <= 25; intPart++) {
                int maxFrac = (intPart == 25) ? 0 : 9;
                for (int frac = 0; frac <= maxFrac; frac++) {
                    double moisture = intPart + frac * 0.1;
                    double deduction = (moisture - 15.0) * 1.2;
                    baremRepository.save(BangBaremKett.builder()
                            .doAmNguyen(BigDecimal.valueOf(intPart))
                            .phanLeThapPhan(BigDecimal.valueOf(frac))
                            .tyLeTruPhanTram(BigDecimal.valueOf(Math.max(0.0, deduction)))
                            .build());
                }
            }
            log.info("Seeded BangBaremKett reference table data.");
        }
    }
}
