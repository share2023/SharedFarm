package com.sharedfarm.entity;

public class Crop {
    private int cropId;
    private String cropName;
    private String variety;
    private int growthCycle;
    private String plantSeason;
    private String organicStandard;

    public Crop() {}

    public int getCropId() { return cropId; }
    public void setCropId(int cropId) { this.cropId = cropId; }
    public String getCropName() { return cropName; }
    public void setCropName(String cropName) { this.cropName = cropName; }
    public String getVariety() { return variety; }
    public void setVariety(String variety) { this.variety = variety; }
    public int getGrowthCycle() { return growthCycle; }
    public void setGrowthCycle(int growthCycle) { this.growthCycle = growthCycle; }
    public String getPlantSeason() { return plantSeason; }
    public void setPlantSeason(String plantSeason) { this.plantSeason = plantSeason; }
    public String getOrganicStandard() { return organicStandard; }
    public void setOrganicStandard(String organicStandard) { this.organicStandard = organicStandard; }
}
