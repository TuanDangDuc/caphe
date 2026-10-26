package com.caphe.entity;
import java.util.UUID;
import com.caphe.entity.DaiLyKyGui;
import com.caphe.entity.MuaVu;
import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.List;

@Entity
@Table(name = "NONGHO")
@Data
@Builder
@AllArgsConstructor
@NoArgsConstructor
public class NongHo {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(name = "NongHoID")
    private UUID id;

    private String hoTen;
    private String soDienThoai;
    private String khuVuc;

    @OneToMany(mappedBy = "nongHo")
    private List<DaiLyKyGui> daiLys;

    @OneToMany(mappedBy = "nongHo")
    private List<MuaVu> muaVus;
}
