package com.example.cintegraded.content;

import com.example.cintegraded.CreatedIntegrated;
import com.example.cintegraded.content.blocks.PropellerShaftBlock;
import com.example.cintegraded.content.blocks.entities.PropellerShaftBlockEntity;
import com.simibubi.create.foundation.data.CreateRegistrate;
import net.minecraft.world.level.block.Block;
import net.minecraft.world.level.block.entity.BlockEntityType;
import net.minecraft.world.level.block.state.BlockBehaviour;
import net.minecraft.world.level.material.MapColor;

public class ModBlocks {
    
    public static void register(CreateRegistrate registrate) {
        registrate.setCreativeTab(CreatedIntegrated.MODID);
        
        // Propeller Shaft (螺旋桨轴)
        PROPELLER_SHAFT = registrate.block("propeller_shaft", PropellerShaftBlock::new)
            .properties(p -> p
                .mapColor(MapColor.METAL)
                .strength(3.0f, 6.0f)
                .requiresCorrectToolForDrops()
                .noOcclusion()
            )
            .blockEntity(PropellerShaftBlockEntity::new)
            .model((ctx, prov) -> prov.existingFile(ctx, "c_integrated:block/PropellerShaft"))
            .register();
    }
    
    public static CreateRegistrate.BlockEntry<PropellerShaftBlock> PROPELLER_SHAFT;
    public static CreateRegistrate.BlockEntityEntry<PropellerShaftBlockEntity> PROPELLER_SHAFT_BLOCK_ENTITY;
}