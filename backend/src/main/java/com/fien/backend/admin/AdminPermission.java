
package com.fien.backend.admin;

import jakarta.persistence.*;

@Entity
@Table(
    name = "adminpermissions",
    uniqueConstraints = {
        @UniqueConstraint(
            name = "uq_admin_permission",
            columnNames = {"adminid", "permission_name"}
        )
    }
)
public class AdminPermission {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "permissionid")
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "adminid", nullable = false)
    private Admin admin;

    @Enumerated(EnumType.STRING)
    @Column(name = "permission_name", nullable = false, length = 100)
    private Permission permissionName;

    public AdminPermission() {
    }

    public Long getId() {
        return id;
    }

    public Admin getAdmin() {
        return admin;
    }

    public void setAdmin(Admin admin) {
        this.admin = admin;
    }

    public Permission getPermissionName() {
        return permissionName;
    }

    public void setPermissionName(Permission permissionName) {
        this.permissionName = permissionName;
    }
}
