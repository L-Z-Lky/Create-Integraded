package com.example.cintegraded.content;

import com.example.cintegraded.CreatedIntegrated;
import com.example.cintegraded.content.items.PropellerBladeItem;
import com.simibubi.create.foundation.data.CreateRegistrate;

public class ModItems {
    
    public static void register(CreateRegistrate registrate) {
        registrate.setCreativeTab(CreatedIntegrated.MODID);
        
        // Propeller Blade (螺旋桨叶片)
        // 使用默认模型位置 c_integrated:item/propeller_blade (对应 models/item/propeller_blade.json)
        PROPELLER_BLADE = registrate.item("propeller_blade", PropellerBladeItem::new)
            .properties(p -> p.stacksTo(64))
            .tag("create:propeller_blades")
            .register();
    }
    
    public static CreateRegistrate.ItemEntry PROPELLER_BLADE;
}