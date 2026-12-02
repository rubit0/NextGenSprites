using UnityEngine;

namespace NextGenSprites
{
    /// <summary>Skips scene color capture for a camera that does not render NextGenSprites refractors.</summary>
    [DisallowMultipleComponent]
    [RequireComponent(typeof(Camera))]
    [AddComponentMenu("NextGenSprites/Skip Sprite Refraction")]
    public sealed class SkipSpriteRefraction : MonoBehaviour
    {
    }
}
