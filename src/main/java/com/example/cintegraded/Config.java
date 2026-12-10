package com.example.cintegraded;

import net.neoforged.fml.ModLoadingContext;
import net.neoforged.fml.config.ModConfig;
import net.neoforged.neoforge.common.ModConfigSpec;

public class Config {
    public static final ModConfigSpec SPEC;
    public static final ModConfigSpec.BooleanValue ENABLE_DEBUG_LOGGING;
    
    static {
        final ModConfigSpec.Builder builder = new ModConfigSpec.Builder();
        
        builder.push("general");
        
        ENABLE_DEBUG_LOGGING = builder
            .comment("Enable debug logging for Create:Integrated")
            .define("enableDebugLogging", false);
        
        builder.pop();
        
        SPEC = builder.build();
    }
}