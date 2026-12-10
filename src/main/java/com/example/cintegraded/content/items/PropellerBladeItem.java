package com.example.cintegraded.content.items;

import com.example.cintegraded.content.blocks.PropellerShaftBlock;
import com.example.cintegraded.content.blocks.entities.PropellerShaftBlockEntity;
import net.minecraft.ChatFormatting;
import net.minecraft.core.BlockPos;
import net.minecraft.core.Direction;
import net.minecraft.network.chat.Component;
import net.minecraft.world.InteractionResult;
import net.minecraft.world.item.Item;
import net.minecraft.world.item.ItemStack;
import net.minecraft.world.item.TooltipFlag;
import net.minecraft.world.item.context.UseOnContext;
import net.minecraft.world.level.Level;
import net.minecraft.world.level.block.state.BlockState;
import org.jetbrains.annotations.Nullable;

import java.util.List;

public class PropellerBladeItem extends Item {
    
    public PropellerBladeItem(Properties properties) {
        super(properties.stacksTo(64));
    }

    @Override
    public InteractionResult useOn(UseOnContext context) {
        Level level = context.getLevel();
        BlockPos pos = context.getClickedPos();
        BlockState state = level.getBlockState(pos);
        
        if (state.getBlock() instanceof PropellerShaftBlock) {
            if (!level.isClientSide) {
                if (level.getBlockEntity(pos) instanceof PropellerShaftBlockEntity be) {
                    ItemStack stack = context.getItemInHand();
                    if (be.tryAddBlade(stack, context.getPlayer())) {
                        stack.shrink(1);
                        return InteractionResult.SUCCESS;
                    }
                }
            }
            return InteractionResult.SUCCESS;
        }
        
        return InteractionResult.PASS;
    }

    @Override
    public void appendHoverText(ItemStack stack, @Nullable Level level, List<Component> tooltip, TooltipFlag flag) {
        tooltip.add(Component.translatable("item.c_integrated.propeller_blade.tooltip").withStyle(ChatFormatting.GRAY));
        tooltip.add(Component.translatable("item.c_integrated.propeller_blade.tooltip2").withStyle(ChatFormatting.BLUE));
        super.appendHoverText(stack, level, tooltip, flag);
    }
}