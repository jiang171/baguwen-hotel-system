package com.ruoyi.hotel.utils;

import java.util.ArrayList;
import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;
import com.ruoyi.common.constant.Constants;
import com.ruoyi.common.core.domain.entity.SysDept;
import com.ruoyi.common.core.domain.entity.SysRole;
import com.ruoyi.common.core.domain.entity.SysUser;
import com.ruoyi.common.core.domain.model.LoginUser;
import com.ruoyi.common.exception.ServiceException;
import com.ruoyi.common.utils.SecurityUtils;
import com.ruoyi.common.utils.StringUtils;
import com.ruoyi.system.mapper.SysDeptMapper;
import com.ruoyi.system.mapper.SysRoleDeptMapper;

/**
 * 数据范围校验工具: 用于按ID查询/修改时校验当前用户是否有权访问该部门数据
 *
 * @author ruoyi
 */
@Component
public class DataScopeUtil
{
    @Autowired
    private SysDeptMapper deptMapper;

    @Autowired
    private SysRoleDeptMapper roleDeptMapper;

    /**
     * 返回当前用户可见部门ID集合; null 表示全部可见(超级管理员或全部数据权限)
     */
    public List<Long> visibleDeptIds()
    {
        LoginUser loginUser = SecurityUtils.getLoginUser();
        if (loginUser == null)
        {
            return new ArrayList<Long>();
        }
        SysUser user = loginUser.getUser();
        if (user.isAdmin())
        {
            return null;
        }
        List<Long> ids = new ArrayList<Long>();
        boolean hasScope = false;
        for (SysRole role : user.getRoles())
        {
            if (!StringUtils.equals(role.getStatus(), "0"))
            {
                continue;
            }
            String scope = role.getDataScope();
            if (Constants.Dept.DATA_SCOPE_ALL.equals(scope))
            {
                return null;
            }
            else if (Constants.Dept.DATA_SCOPE_CUSTOM.equals(scope))
            {
                List<Long> custom = roleDeptMapper.selectDeptIdsByRoleId(role.getRoleId());
                if (custom != null)
                {
                    ids.addAll(custom);
                }
                hasScope = true;
            }
            else if (Constants.Dept.DATA_SCOPE_DEPT.equals(scope))
            {
                ids.add(user.getDeptId());
                hasScope = true;
            }
            else if (Constants.Dept.DATA_SCOPE_DEPT_AND_CHILD.equals(scope))
            {
                ids.add(user.getDeptId());
                List<SysDept> children = deptMapper.selectChildrenDeptById(user.getDeptId());
                for (SysDept d : children)
                {
                    ids.add(d.getDeptId());
                }
                hasScope = true;
            }
            else if (Constants.Dept.DATA_SCOPE_SELF.equals(scope))
            {
                // 仅本人数据权限: 部门维度不可见
                hasScope = true;
            }
        }
        return hasScope ? ids : null;
    }

    /**
     * 校验当前用户是否有权访问该部门的数据
     */
    public void checkDept(Long deptId)
    {
        if (deptId == null)
        {
            return;
        }
        List<Long> ids = visibleDeptIds();
        if (ids != null && !ids.contains(deptId))
        {
            throw new ServiceException("无权访问该数据");
        }
    }
}
