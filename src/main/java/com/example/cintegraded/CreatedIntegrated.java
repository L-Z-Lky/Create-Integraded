package com.example.cintegraded;

import com.example.cintegraded.client.PropellerShaftBlockEntityRenderer;
import com.example.cintegraded.content.ModBlocks;
import com.example.cintegraded.content.ModItems;
import com.example.cintegraded.content.blocks.entities.PropellerShaftBlockEntity;
import com.mojang.logging.LogUtils;
import com.simibubi.create.foundation.data.CreateRegistrate;
import net.neoforged.api.distmarker.Dist;
import net.neoforged.bus.api.IEventBus;
import net.neoforged.bus.api.SubscribeEvent;
import net.neoforged.fml.ModContainer;
import net.neoforged.fml.common.Mod;
import net.neoforged.fml.config.ModConfig;
import net.neoforged.fml.event.lifecycle.FMLClientSetupEvent;
import net.neoforged.fml.event.lifecycle.FMLCommonSetupEvent;
import net.neoforged.neoforge.client.event.EntityRenderersEvent;
import net.neoforged.neoforge.common.NeoForge;
import net.neoforged.neoforge.event.server.ServerStartingEvent;
import net.neoforged.neoforge.registries.DeferredRegister;
import net.minecraft.client.renderer.blockentity.BlockEntityRenderers;
import net.minecraft.world.level.block.entity.BlockEntityType;
import org.slf4j.Logger;

@Mod(CreatedIntegrated.MODID)
public class CreatedIntegrated {
    public static final String MODID = "c:integraded";
    public static final String NAME = "Create:Integrated";
    public static final String VERSION = "1.0.0";
    
    // CreateRegistrate is the standard way to register blocks, items, etc. in Create addons
    public static final CreateRegistrate REGISTRATE = CreateRegistrate.create(MODID);
    
    // Block Entity Types registry
    public static final DeferredRegister<BlockEntityType<?>> BLOCK_ENTITY_TYPES = 
        DeferredRegister.createBlocks(MODID);
    
    // Propeller Shaft Block Entity
    public static final DeferredRegister<BlockEntityType<?>>.DeferredBlock<BlockEntityType<PropellerShaftBlockEntity>> PROPELLER_SHAFT_BLOCK_ENTITY = 
        BLOCK_ENTITY_TYPES.register("propeller_shaft", 
            () -> BlockEntityType.Builder.of(PropellerShaftBlockEntity::new, ModBlocks.PROPELLER_SHAFT.get()).build(null));
    
    private static final Logger LOGGER = LogUtils.getLogger();

    public CreatedIntegrated(IEventBus modEventBus, ModContainer modContainer) {
        // Register the registrate instance for block/item registration
        REGISTRATE.registerEventListeners(modEventBus);
        
        // Register block entities
        BLOCK_ENTITY_TYPES.register(modEventBus);
        
        // Register blocks/items
        ModBlocks.register(REGISTRATE);
        ModItems.register(REGISTRATE);
        
        modEventBus.addListener(this::commonSetup);
        modEventBus.addListener(this::clientSetup);
        
        // Register client-only event handlers
        modEventBus.addListener(this::registerRenderers);
        
        NeoForge.EVENT_BUS.register(this);
        
        modContainer.registerConfig(ModConfig.Type.COMMON, Config.SPEC);
        
        LOGGER.info("{} v{} loaded!", NAME, VERSION);
    }

    private void commonSetup(final FMLCommonSetupEvent event) {
        LOGGER.info("Common setup for {}", NAME);
    }

    private void clientSetup(final FMLClientSetupEvent event) {
        LOGGER.info("Client setup for {}", NAME);
    }

    private void registerRenderers(final EntityRenderersEvent.RegisterRenderers event) {
        event.registerBlockEntityRenderer(
            PROPELLER_SHAFT_BLOCK_ENTITY.get(), 
            PropellerShaftBlockEntityRenderer::new
        );
    }

    @SubscribeEvent
    public void onServerStarting(ServerStartingEvent event) {
        LOGGER.info("Server starting for {}", NAME);
    }
}