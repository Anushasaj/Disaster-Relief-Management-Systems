package com.disaster.management.model.entity;

import com.disaster.management.model.enums.AvailabilityStatus;
import jakarta.persistence.*;
import jakarta.validation.constraints.NotBlank;

/**
 * MODEL CLASS - Volunteer Entity
 * Represents a volunteer who assists in disaster relief activities
 */
@Entity
@Table(name = "volunteers")
public class Volunteer extends User {

    @NotBlank(message = "Skill set is required")
    @Column(name = "skill_set", length = 200)
    private String skillSet;

    @Enumerated(EnumType.STRING)
    @Column(name = "availability", length = 20)
    private AvailabilityStatus availability;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "assigned_center_id")
    private ReliefCenter assignedCenter;

    @Column(length = 500)
    private String certifications;

    @Column(name = "hours_served")
    private Integer hoursServed = 0;

    // Constructors
    public Volunteer() {
        super();
    }

    public Volunteer(String skillSet, AvailabilityStatus availability) {
        super();
        this.skillSet = skillSet;
        this.availability = availability;
    }

    // Getters and Setters
    public String getSkillSet() {
        return skillSet;
    }

    public void setSkillSet(String skillSet) {
        this.skillSet = skillSet;
    }

    public AvailabilityStatus getAvailability() {
        return availability;
    }

    public void setAvailability(AvailabilityStatus availability) {
        this.availability = availability;
    }

    public ReliefCenter getAssignedCenter() {
        return assignedCenter;
    }

    public void setAssignedCenter(ReliefCenter assignedCenter) {
        this.assignedCenter = assignedCenter;
    }

    public String getCertifications() {
        return certifications;
    }

    public void setCertifications(String certifications) {
        this.certifications = certifications;
    }

    public Integer getHoursServed() {
        return hoursServed;
    }

    public void setHoursServed(Integer hoursServed) {
        this.hoursServed = hoursServed;
    }

    // Business methods specific to Volunteer
    public void updateAvailability(AvailabilityStatus newStatus) {
        this.availability = newStatus;
        System.out.println("Volunteer " + getName() + " availability updated to: " + newStatus);
    }

    public void viewAssignedTasks() {
        System.out.println("Viewing assigned tasks for volunteer: " + getName());
    }
}
