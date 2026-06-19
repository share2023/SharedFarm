package com.sharedfarm.entity;

import java.math.BigDecimal;

public class Plot {
    private int plotId;
    private String plotName;
    private String location;
    private double area;
    private String soilType;
    private String facilities;
    private BigDecimal rentPrice;
    private String status;
    private int farmId;

    public Plot() {}

    public int getPlotId() { return plotId; }
    public void setPlotId(int plotId) { this.plotId = plotId; }
    public String getPlotName() { return plotName; }
    public void setPlotName(String plotName) { this.plotName = plotName; }
    public String getLocation() { return location; }
    public void setLocation(String location) { this.location = location; }
    public double getArea() { return area; }
    public void setArea(double area) { this.area = area; }
    public String getSoilType() { return soilType; }
    public void setSoilType(String soilType) { this.soilType = soilType; }
    public String getFacilities() { return facilities; }
    public void setFacilities(String facilities) { this.facilities = facilities; }
    public BigDecimal getRentPrice() { return rentPrice; }
    public void setRentPrice(BigDecimal rentPrice) { this.rentPrice = rentPrice; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    public int getFarmId() { return farmId; }
    public void setFarmId(int farmId) { this.farmId = farmId; }
}
