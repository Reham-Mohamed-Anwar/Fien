package com.fien.backend.location;

import jakarta.persistence.*;

@Entity
@Table(
    name = "cities",
    uniqueConstraints = {
        @UniqueConstraint(
            name = "uq_city_name_per_governorate",
            columnNames = {"name_en", "governorate_id"}
        ),
        @UniqueConstraint(
            name = "uq_city_id_governorate",
            columnNames = {"id", "governorate_id"}
        )
    }
)
public class City {

    @Id
    private Long id;

    @Column(name = "name_ar", nullable = false, length = 150)
    private String nameAr;

    @Column(name = "name_en", nullable = false, length = 150)
    private String nameEn;

    @Enumerated(EnumType.STRING)
    @Column(name = "unit_type", nullable = false, length = 30)
    private AdministrativeUnitType unitType;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "governorate_id", nullable = false)
    private Governorate governorate;

    public City() {
    }

    public City(
        Long id,
        String nameAr,
        String nameEn,
        AdministrativeUnitType unitType,
        Governorate governorate
    ) {
        this.id = id;
        this.nameAr = nameAr;
        this.nameEn = nameEn;
        this.unitType = unitType;
        this.governorate = governorate;
    }

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public String getNameAr() {
        return nameAr;
    }

    public void setNameAr(String nameAr) {
        this.nameAr = nameAr;
    }

    public String getNameEn() {
        return nameEn;
    }

    public void setNameEn(String nameEn) {
        this.nameEn = nameEn;
    }

    public AdministrativeUnitType getUnitType() {
        return unitType;
    }

    public void setUnitType(AdministrativeUnitType unitType) {
        this.unitType = unitType;
    }

    public Governorate getGovernorate() {
        return governorate;
    }

    public void setGovernorate(Governorate governorate) {
        this.governorate = governorate;
    }
}