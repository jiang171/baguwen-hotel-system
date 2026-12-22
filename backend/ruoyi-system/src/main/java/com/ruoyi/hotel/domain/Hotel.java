package com.ruoyi.hotel.domain;

import java.math.BigDecimal;
import org.apache.commons.lang3.builder.ToStringBuilder;
import org.apache.commons.lang3.builder.ToStringStyle;
import com.ruoyi.common.annotation.Excel;
import com.ruoyi.common.core.domain.BaseEntity;

/**
 * 酒店信息对象 hotel
 *
 * @author ruoyi
 */
public class Hotel extends BaseEntity
{
    private static final long serialVersionUID = 1L;

    /** 酒店ID */
    private Long hotelId;

    /** 关联部门ID(数据权限) */
    @Excel(name = "关联部门ID")
    private Long deptId;

    /** 所属分公司名称 */
    @Excel(name = "所属分公司")
    private String parentDeptName;

    /** 所属分公司ID(新增酒店时选择) */
    private Long parentId;

    /** 酒店名称 */
    @Excel(name = "酒店名称")
    private String hotelName;

    /** 酒店编号 */
    @Excel(name = "酒店编号")
    private String hotelCode;

    /** 所属星级 */
    @Excel(name = "所属星级")
    private String starLevel;

    /** 所在城市 */
    @Excel(name = "所在城市")
    private String city;

    /** 详细地址 */
    @Excel(name = "详细地址")
    private String address;

    /** 联系电话 */
    @Excel(name = "联系电话")
    private String phone;

    /** 营业时间 */
    @Excel(name = "营业时间")
    private String businessHours;

    /** 酒店状态(0营业中 1装修中 2已停业) */
    @Excel(name = "酒店状态", readConverterExp = "0=营业中,1=装修中,2=已停业")
    private String status;

    /** 评分(0-5) */
    @Excel(name = "评分")
    private BigDecimal score;

    /** 点评数 */
    @Excel(name = "点评数")
    private Integer reviewCount;

    /** 最低房价(列表展示, 只读, 由房型价格聚合) */
    private BigDecimal minPrice;

    /** 负责人 */
    @Excel(name = "负责人")
    private String manager;

    /** 负责人电话 */
    @Excel(name = "负责人电话")
    private String managerPhone;

    public void setHotelId(Long hotelId)
    {
        this.hotelId = hotelId;
    }

    public Long getHotelId()
    {
        return hotelId;
    }

    public void setDeptId(Long deptId)
    {
        this.deptId = deptId;
    }

    public Long getDeptId()
    {
        return deptId;
    }

    public void setParentDeptName(String parentDeptName)
    {
        this.parentDeptName = parentDeptName;
    }

    public String getParentDeptName()
    {
        return parentDeptName;
    }

    public void setParentId(Long parentId)
    {
        this.parentId = parentId;
    }

    public Long getParentId()
    {
        return parentId;
    }

    public void setHotelName(String hotelName)
    {
        this.hotelName = hotelName;
    }

    public String getHotelName()
    {
        return hotelName;
    }

    public void setHotelCode(String hotelCode)
    {
        this.hotelCode = hotelCode;
    }

    public String getHotelCode()
    {
        return hotelCode;
    }

    public void setStarLevel(String starLevel)
    {
        this.starLevel = starLevel;
    }

    public String getStarLevel()
    {
        return starLevel;
    }

    public void setCity(String city)
    {
        this.city = city;
    }

    public String getCity()
    {
        return city;
    }

    public void setAddress(String address)
    {
        this.address = address;
    }

    public String getAddress()
    {
        return address;
    }

    public void setPhone(String phone)
    {
        this.phone = phone;
    }

    public String getPhone()
    {
        return phone;
    }

    public void setBusinessHours(String businessHours)
    {
        this.businessHours = businessHours;
    }

    public String getBusinessHours()
    {
        return businessHours;
    }

    public void setStatus(String status)
    {
        this.status = status;
    }

    public String getStatus()
    {
        return status;
    }

    public void setScore(BigDecimal score)
    {
        this.score = score;
    }

    public BigDecimal getScore()
    {
        return score;
    }

    public void setReviewCount(Integer reviewCount)
    {
        this.reviewCount = reviewCount;
    }

    public Integer getReviewCount()
    {
        return reviewCount;
    }

    public void setMinPrice(BigDecimal minPrice)
    {
        this.minPrice = minPrice;
    }

    public BigDecimal getMinPrice()
    {
        return minPrice;
    }

    public void setManager(String manager)
    {
        this.manager = manager;
    }

    public String getManager()
    {
        return manager;
    }

    public void setManagerPhone(String managerPhone)
    {
        this.managerPhone = managerPhone;
    }

    public String getManagerPhone()
    {
        return managerPhone;
    }

    @Override
    public String toString() {
        return new ToStringBuilder(this,ToStringStyle.MULTI_LINE_STYLE)
            .append("hotelId", getHotelId())
            .append("deptId", getDeptId())
            .append("hotelName", getHotelName())
            .append("hotelCode", getHotelCode())
            .append("starLevel", getStarLevel())
            .append("city", getCity())
            .append("address", getAddress())
            .append("phone", getPhone())
            .append("businessHours", getBusinessHours())
            .append("status", getStatus())
            .append("score", getScore())
            .append("reviewCount", getReviewCount())
            .append("minPrice", getMinPrice())
            .append("manager", getManager())
            .append("managerPhone", getManagerPhone())
            .append("createBy", getCreateBy())
            .append("createTime", getCreateTime())
            .append("updateBy", getUpdateBy())
            .append("updateTime", getUpdateTime())
            .append("remark", getRemark())
            .toString();
    }
}
