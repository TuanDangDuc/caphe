package com.caphe.service;

import com.caphe.config.NongHoUserDetails;
import com.caphe.entity.NongHo;
import com.caphe.repository.NongHoRepository;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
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
        NongHo nongHo = nongHoRepository.findBySoDienThoai(identifier)
            .or(() -> nongHoRepository.findByEmailIgnoreCase(identifier))
            .orElseThrow(() -> new UsernameNotFoundException("Không tìm thấy nông hộ"));
        return new NongHoUserDetails(nongHo.getId(), identifier, List.of(new SimpleGrantedAuthority("ROLE_NONG_HO")));
    }
}
