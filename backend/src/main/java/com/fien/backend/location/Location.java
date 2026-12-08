
package com.fien.backend.location;

import jakarta.persistence.*;

@Entity
@Table(name = "locations")
public class Location {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "locationid", nullable = false)
    private Long id;

    @Column(name = "governorate", nullable = false, length = 100)
    private String governorate;

    @Column(name = "city", nullable = false, length = 100)
    private String city;

    @Column(name = "street", length = 255)
    private String street;

    public Location() {
    }

    public Long getId() {
        return id;
    }

    public String getGovernorate() {
        return governorate;
    }

    public void setGovernorate(String governorate) {
        this.governorate = governorate;
    }

    public String getCity() {
        return city;
    }

    public void setCity(String city) {
        this.city = city;
    }

    public String getStreet() {
        return street;
    }

    public void setStreet(String street) {
        this.street = street;
    }
}
