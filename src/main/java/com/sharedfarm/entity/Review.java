package com.sharedfarm.entity;

import java.util.Date;

/**
 * 商品评价实体
 * 对应 SQL Server 表 review
 */
public class Review {
    private int reviewId;
    private int productId;
    private int memberId;
    private int rating;        // 1-5 星
    private String content;    // 评价内容
    private Date reviewDate;

    // JOIN display fields
    private String memberName;
    private String productName;

    public Review() {}

    public int getReviewId() { return reviewId; }
    public void setReviewId(int reviewId) { this.reviewId = reviewId; }
    public int getProductId() { return productId; }
    public void setProductId(int productId) { this.productId = productId; }
    public int getMemberId() { return memberId; }
    public void setMemberId(int memberId) { this.memberId = memberId; }
    public int getRating() { return rating; }
    public void setRating(int rating) { this.rating = rating; }
    public String getContent() { return content; }
    public void setContent(String content) { this.content = content; }
    public Date getReviewDate() { return reviewDate; }
    public void setReviewDate(Date reviewDate) { this.reviewDate = reviewDate; }
    public String getMemberName() { return memberName; }
    public void setMemberName(String memberName) { this.memberName = memberName; }
    public String getProductName() { return productName; }
    public void setProductName(String productName) { this.productName = productName; }
}
