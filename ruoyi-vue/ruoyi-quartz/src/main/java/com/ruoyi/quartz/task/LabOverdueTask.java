package com.ruoyi.quartz.task;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;
import com.ruoyi.lab.service.ILabBorrowRecordService;

/**
 * 实验室设备借用逾期扫描定时任务
 * <p>
 * 在“系统监控 - 定时任务”中配置调用目标：labOverdueTask.markOverdue()，
 * 默认每 5 分钟执行一次，将超过应归还时间仍未归还的借用记录标记为“逾期”。
 *
 * @author 第十组
 */
@Component("labOverdueTask")
public class LabOverdueTask
{
    private static final Logger log = LoggerFactory.getLogger(LabOverdueTask.class);

    @Autowired
    private ILabBorrowRecordService borrowRecordService;

    public void markOverdue()
    {
        int rows = borrowRecordService.markOverdue();
        log.info("【实验室设备管理】借用逾期扫描完成，本次更新 {} 条逾期记录", rows);
    }
}