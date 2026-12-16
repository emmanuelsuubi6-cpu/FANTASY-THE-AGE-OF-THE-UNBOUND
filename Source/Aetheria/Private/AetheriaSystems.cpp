#include "AetheriaSystems.h"
#include "Modules/ModuleManager.h"
IMPLEMENT_MODULE(FDefaultModuleImpl, Aetheria)
static float Attr(float V) { return FMath::Clamp(V, 0.f, 100.f); }
float UAetheriaRuleLibrary::CalculateBindingChance(float RitualQuality, float Charisma, float Wisdom, float Intelligence, float Willpower, float ArcaneAffinity, float Luck, float EntityWill, float VesselMismatch)
{
    const float Score = RitualQuality + Attr(Charisma)*.10f + Attr(Wisdom)*.12f + Attr(Intelligence)*.12f + Attr(Willpower)*.10f + Attr(ArcaneAffinity)*.16f + Attr(Luck)*.05f - Attr(EntityWill)*.18f - FMath::Max(0.f,VesselMismatch);
    return FMath::Clamp(Score,5.f,95.f);
}
float UAetheriaRuleLibrary::CalculateMercyRequestChance(float BaseChance, const FAetheriaPersonality& Mind)
{
    const float Score = BaseChance + Attr(Mind.FearOfDeath)*.18f + Attr(Mind.Desperation)*.22f + Attr(Mind.SelfPreservation)*.12f - Attr(Mind.Pride)*.16f - Attr(Mind.Willpower)*.10f;
    return FMath::Clamp(Score,0.f,95.f);
}
