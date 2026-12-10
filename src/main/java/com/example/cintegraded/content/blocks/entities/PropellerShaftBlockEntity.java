package com.example.cintegraded.content.blocks.entities;

import com.example.cintegraded.CreatedIntegrated;
import com.example.cintegraded.content.ModItems;
import com.simibubi.create.api.equipment.goggles.IHaveGoggleInformation;
import com.simibubi.create.content.kinetics.base.KineticBlockEntity;
import com.simibubi.create.content.kinetics.simpleRelays.ICogWheel;
import net.minecraft.core.BlockPos;
import net.minecraft.core.Direction;
import net.minecraft.core.HolderLookup;
import net.minecraft.nbt.CompoundTag;
import net.minecraft.network.chat.Component;
import net.minecraft.world.InteractionHand;
import net.minecraft.world.InteractionResult;
import net.minecraft.world.entity.player.Player;
import net.minecraft.world.item.ItemStack;
import net.minecraft.world.level.Level;
import net.minecraft.world.level.block.entity.BlockEntityType;
import net.minecraft.world.level.block.state.BlockState;
import net.minecraft.world.phys.BlockHitResult;
import org.jetbrains.annotations.Nullable;

import java.util.List;

public class PropellerShaftBlockEntity extends KineticBlockEntity implements ICogWheel, IHaveGoggleInformation {
    
    // 叶片安装槽位 (0-5，最多6个)
    private final boolean[] bladeSlots = new boolean[6];
    private int installedBlades = 0;
    
    // 旋转模式：true = 顺时针吸气, false = 顺时针排气
    private boolean clockwiseIntake = true;
    
    // 视觉旋转角度 (用于渲染叶片旋转)
    private float visualAngle = 0f;
    private float prevVisualAngle = 0f;
    
    // 目标旋转速度
    private float targetSpeed = 0f;
    
    public PropellerShaftBlockEntity(BlockPos pos, BlockState state) {
        super(CreatedIntegrated.PROPELLER_SHAFT_BLOCK_ENTITY.get(), pos, state);
    }

    @Override
    public void tick() {
        super.tick();
        
        prevVisualAngle = visualAngle;
        
        if (level.isClientSide) {
            // 客户端视觉旋转插值
            visualAngle += targetSpeed * 0.1f;
            visualAngle %= 360f;
            return;
        }
        
        // 服务端逻辑：检查后方应力输入和红石信号
        // 后方是 FACING 方向的相反面
        Direction facing = getBlockState().getValue(PropellerShaftBlock.FACING);
        Direction backDirection = facing.getOpposite();
        
        // 检查是否有来自后方的应力
        boolean hasStressFromBack = getSpeed() != 0;
        
        // 检查后方是否有红石信号
        BlockPos backPos = getBlockPos().relative(backDirection);
        boolean hasRedstoneSignal = level.hasSignal(backPos, backDirection);
        
        if (hasStressFromBack && hasRedstoneSignal && installedBlades > 0) {
            // 计算目标速度，考虑旋转模式
            float speed = Math.abs(getSpeed());
            targetSpeed = clockwiseIntake ? speed : -speed;
        } else {
            targetSpeed = 0f;
        }
        
        // 同步给客户端
        if (targetSpeed != 0 || visualAngle != 0) {
            sendData();
        }
    }

    // 尝试安装叶片
    public boolean tryAddBlade(ItemStack stack, Player player) {
        if (installedBlades >= 6) {
            if (player != null) {
                player.displayClientMessage(Component.translatable("block.c_integrated.propeller_shaft.full").withStyle(net.minecraft.ChatFormatting.RED), true);
            }
            return false;
        }
        
        // 找到第一个空槽位
        for (int i = 0; i < 6; i++) {
            if (!bladeSlots[i]) {
                bladeSlots[i] = true;
                installedBlades++;
                
                // 更新方块状态触发重新渲染
                setChanged();
                level.sendBlockUpdated(getBlockPos(), getBlockState(), getBlockState(), 3);
                
                if (player != null) {
                    player.displayClientMessage(Component.translatable("block.c_integrated.propeller_shaft.blade_installed", installedBlades).withStyle(net.minecraft.ChatFormatting.GREEN), true);
                }
                return true;
            }
        }
        return false;
    }

    // 移除叶片 (右键空手移除)
    public boolean tryRemoveBlade(Player player) {
        if (installedBlades <= 0) {
            return false;
        }
        
        // 从最后一个开始移除
        for (int i = 5; i >= 0; i--) {
            if (bladeSlots[i]) {
                bladeSlots[i] = false;
                installedBlades--;
                
                // 掉落物品
                if (!level.isClientSide) {
                    ItemStack bladeStack = new ItemStack(ModItems.PROPELLER_BLADE.get());
                    net.minecraft.world.entity.item.ItemEntity itemEntity = new net.minecraft.world.entity.item.ItemEntity(level, 
                        getBlockPos().getX() + 0.5, getBlockPos().getY() + 1.5, getBlockPos().getZ() + 0.5, bladeStack);
                    level.addFreshEntity(itemEntity);
                }
                
                setChanged();
                level.sendBlockUpdated(getBlockPos(), getBlockState(), getBlockState(), 3);
                
                if (player != null) {
                    player.displayClientMessage(Component.translatable("block.c_integrated.propeller_shaft.blade_removed", installedBlades).withStyle(net.minecraft.ChatFormatting.YELLOW), true);
                }
                return true;
            }
        }
        return false;
    }

    // 切换旋转模式
    public void toggleRotationMode() {
        clockwiseIntake = !clockwiseIntake;
        setChanged();
        level.sendBlockUpdated(getBlockPos(), getBlockState(), getBlockState(), 3);
        
        // 发送给客户端
        if (!level.isClientSide) {
            sendData();
        }
    }

    public boolean isClockwiseIntake() {
        return clockwiseIntake;
    }

    public int getInstalledBlades() {
        return installedBlades;
    }

    public boolean hasBladeAt(int slot) {
        return slot >= 0 && slot < 6 && bladeSlots[slot];
    }

    public float getVisualAngle(float partialTicks) {
        return prevVisualAngle + (visualAngle - prevVisualAngle) * partialTicks;
    }

    @Override
    public void write(CompoundTag compound, HolderLookup.Provider registries, boolean clientPacket) {
        super.write(compound, registries, clientPacket);
        
        compound.putInt("installedBlades", installedBlades);
        compound.putBoolean("clockwiseIntake", clockwiseIntake);
        compound.putFloat("visualAngle", visualAngle);
        
        // 保存叶片槽位
        for (int i = 0; i < 6; i++) {
            compound.putBoolean("bladeSlot" + i, bladeSlots[i]);
        }
    }

    @Override
    public void read(CompoundTag compound, HolderLookup.Provider registries, boolean clientPacket) {
        super.read(compound, registries, clientPacket);
        
        installedBlades = compound.getInt("installedBlades");
        clockwiseIntake = compound.getBoolean("clockwiseIntake");
        visualAngle = compound.getFloat("visualAngle");
        prevVisualAngle = visualAngle;
        
        for (int i = 0; i < 6; i++) {
            bladeSlots[i] = compound.getBoolean("bladeSlot" + i);
        }
    }

    @Override
    public void addBehaviours(com.simibubi.create.foundation.blockEntity.behaviour.BlockEntityBehaviour.Builder builder) {
        super.addBehaviours(builder);
    }

    @Override
    public float calculateStressApplied() {
        // 基础应力 + 每个叶片增加应力
        return 16f + installedBlades * 8f;
    }

    @Override
    public boolean canConnectTo(Direction direction) {
        // 只能从后方接入应力
        Direction facing = getBlockState().getValue(PropellerShaftBlock.FACING);
        return direction == facing.getOpposite();
    }

    @Override
    public boolean addToGoggleTooltip(List<Component> tooltip, boolean isPlayerSneaking) {
        tooltip.add(Component.translatable("block.c_integrated.propeller_shaft.goggle.blades", installedBlades));
        tooltip.add(Component.translatable("block.c_integrated.propeller_shaft.goggle.mode", 
            clockwiseIntake ? Component.translatable("block.c_integrated.propeller_shaft.mode.intake") 
                           : Component.translatable("block.c_integrated.propeller_shaft.mode.exhaust")));
        tooltip.add(Component.translatable("block.c_integrated.propeller_shaft.goggle.stress", calculateStressApplied()));
        return true;
    }

    @Override
    public InteractionResult onActivated(Player player, InteractionHand hand, BlockHitResult hitResult) {
        ItemStack heldItem = player.getItemInHand(hand);
        
        // 空手右键切换模式 (潜行+右键)
        if (heldItem.isEmpty() && player.isShiftKeyDown()) {
            if (!level.isClientSide) {
                toggleRotationMode();
                player.displayClientMessage(Component.translatable("block.c_integrated.propeller_shaft.mode_changed", 
                    clockwiseIntake ? Component.translatable("block.c_integrated.propeller_shaft.mode.intake") 
                                   : Component.translatable("block.c_integrated.propeller_shaft.mode.exhaust")), true);
            }
            return InteractionResult.SUCCESS;
        }
        
        // 空手右键移除叶片 (不潜行)
        if (heldItem.isEmpty() && !player.isShiftKeyDown() && installedBlades > 0) {
            if (!level.isClientSide) {
                tryRemoveBlade(player);
            }
            return InteractionResult.SUCCESS;
        }
        
        return InteractionResult.PASS;
    }
}