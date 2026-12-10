package com.example.cintegraded.client;

import com.example.cintegraded.CreatedIntegrated;
import com.example.cintegraded.content.ModItems;
import com.example.cintegraded.content.blocks.entities.PropellerShaftBlockEntity;
import com.mojang.blaze3d.vertex.PoseStack;
import com.mojang.math.Axis;
import net.minecraft.client.Minecraft;
import net.minecraft.client.renderer.MultiBufferSource;
import net.minecraft.client.renderer.blockentity.BlockEntityRenderer;
import net.minecraft.client.renderer.blockentity.BlockEntityRendererProvider;
import net.minecraft.client.renderer.RenderType;
import net.minecraft.resources.ResourceLocation;
import net.minecraft.world.item.ItemDisplayContext;
import net.minecraft.world.item.ItemStack;

public class PropellerShaftBlockEntityRenderer implements BlockEntityRenderer<PropellerShaftBlockEntity> {
    
    private static final ResourceLocation BLADE_MODEL_LOCATION = new ResourceLocation(CreatedIntegrated.MODID, "item/propeller_blade");
    
    public PropellerShaftBlockEntityRenderer(BlockEntityRendererProvider.Context context) {
    }

    @Override
    public void render(PropellerShaftBlockEntity be, float partialTicks, PoseStack poseStack, MultiBufferSource bufferSource, int packedLight, int packedOverlay) {
        if (be.getInstalledBlades() <= 0) return;
        
        // 第二个方块元素的位置 (从模型中: from=[6,3,6] to=[10,7,10])
        // 中心点: (8, 5, 8) 在 16x16x16 坐标系中
        // 转换为相对坐标: (0.5, 0.3125, 0.5)
        float centerX = 0.5f;
        float centerY = 5f / 16f; // 0.3125
        float centerZ = 0.5f;
        
        // 叶片安装半径
        float radius = 0.35f;
        
        // 基础旋转角度 (视觉旋转)
        float baseAngle = be.getVisualAngle(partialTicks);
        
        // 旋转模式影响叶片初始角度偏移
        float modeOffset = be.isClockwiseIntake() ? 0f : 180f;
        
        poseStack.pushPose();
        poseStack.translate(centerX, centerY, centerZ);
        
        // 渲染每个已安装的叶片
        for (int i = 0; i < 6; i++) {
            if (!be.hasBladeAt(i)) continue;
            
            poseStack.pushPose();
            
            // 计算叶片角度 (6个叶片均匀分布，每个60度)
            float bladeAngle = baseAngle + modeOffset + (i * 60f);
            
            // 旋转到叶片位置
            poseStack.mulPose(Axis.YP.rotationDegrees(bladeAngle));
            
            // 向外平移到安装半径
            poseStack.translate(radius, 0, 0);
            
            // 叶片倾斜 45 度 (围绕 X 轴旋转)
            poseStack.mulPose(Axis.XP.rotationDegrees(45f));
            
            // 渲染叶片物品模型
            ItemStack bladeStack = new ItemStack(ModItems.PROPELLER_BLADE.get());
            Minecraft.getInstance().getItemRenderer().render(
                bladeStack,
                ItemDisplayContext.NONE,
                false,
                poseStack,
                bufferSource,
                packedLight,
                packedOverlay,
                be.level,
                0
            );
            
            poseStack.popPose();
        }
        
        poseStack.popPose();
    }

    @Override
    public boolean shouldRenderOffScreen(PropellerShaftBlockEntity be) {
        return true;
    }

    @Override
    public int getViewDistance() {
        return 64;
    }
}