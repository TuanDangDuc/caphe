package com.caphe.service;

import com.caphe.repository.NongHoRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.userdetails.User;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class NongHoUserDetailsService implements UserDetailsService {
    private final NongHoRepository nongHoRepository;

    @Override
    public UserDetails loadUserByUsername(String identifier) throws UsernameNotFoundException {
        nongHoRepository.findBySoDienThoai(identifier)
            .or(() -> nongHoRepository.findByEmailIgnoreCase(identifier))
            .orElseThrow(() -> new UsernameNotFoundException("Không tìm thấy nông hộ"));
        return User.withUsername(identifier).password("").authorities("ROLE_NONG_HO").build();
    }
}
