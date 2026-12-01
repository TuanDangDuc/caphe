package com.caphe.entity;
import java.util.UUID;
import com.caphe.entity.SoDaiLyKyGui;
import com.caphe.entity.MuaVu;
import com.fasterxml.jackson.annotation.JsonIgnore;
import com.fasterxml.jackson.annotation.JsonManagedReference;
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
    @Column(unique = true)
    private String soDienThoai;
    @Column(unique = true)
    private String email;
    private String khuVuc;

    @JsonIgnore
    private String matKhau;

    @OneToMany(
            mappedBy = "nongHo",
            cascade = CascadeType.ALL,
            orphanRemoval = true
    )
    @JsonManagedReference
    private List<SoDaiLyKyGui> daiLys;

    @OneToMany(
            mappedBy = "nongHo",
            cascade = CascadeType.ALL,
            orphanRemoval = true
    )
    @JsonManagedReference
    private List<MuaVu> muaVus;
}
