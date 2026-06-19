package com.sharedfarm.entity;

import java.util.Date;

public class FarmingCropDetail {
    private int recordId;
    private int cropId;
    private double plantArea;
    private Date sowDate;
    private Date expectedHarvestDate;

    // JOIN display fields
    private Crop crop;

    public FarmingCropDetail() {}

    public int getRecordId() { return recordId; }
    public void setRecordId(int recordId) { this.recordId = recordId; }
    public int getCropId() { return cropId; }
    public void setCropId(int cropId) { this.cropId = cropId; }
    public double getPlantArea() { return plantArea; }
    public void setPlantArea(double plantArea) { this.plantArea = plantArea; }
    public Date getSowDate() { return sowDate; }
    public void setSowDate(Date sowDate) { this.sowDate = sowDate; }
    public Date getExpectedHarvestDate() { return expectedHarvestDate; }
    public void setExpectedHarvestDate(Date expectedHarvestDate) { this.expectedHarvestDate = expectedHarvestDate; }
    public Crop getCrop() { return crop; }
    public void setCrop(Crop crop) { this.crop = crop; }
}
