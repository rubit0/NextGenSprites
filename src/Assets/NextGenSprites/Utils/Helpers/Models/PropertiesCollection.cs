// NextGen Sprites (copyright) 2015 Ruben de la Torre, www.studio-delatorre.com

using UnityEngine;

namespace NextGenSprites.PropertiesCollections
{
    [System.Serializable]
    [HelpURL("http://wiki.next-gen-sprites.com/doku.php?id=scripting:propertiescollection")]
    public class PropertiesCollection : ScriptableObject
    {
        [System.Serializable]
        public class TextureTargets
        {
            public ShaderTexture Target;
            public Texture Value;
        }

        [System.Serializable]
        public class FloatTargets
        {
            public ShaderFloat Target;
            public float Value;
        }

        [System.Serializable]
        public class Vector4Targets
        {
            public ShaderVector4 Target;
            public Vector4 Value;
        }

        [System.Serializable]
        public class TintTargets
        {
            public ShaderColor Target;
            public Color Value;
        }

        [System.Serializable]
        public class FeatureTargets
        {
            public ShaderFeatureRuntime Target;
            public bool Value;
        }

        public string CollectionName;
        public TextureTargets[] Textures;
        public FloatTargets[] Floats;
        public Vector4Targets[] Vector4s;
        public TintTargets[] Tints;
        public FeatureTargets[] Features;

        /// <summary>Applies the stored values and feature states to a material.</summary>
        public void ApplyTo(Material material)
        {
            foreach (var texture in Textures ?? System.Array.Empty<TextureTargets>())
                material.SetTexture(texture.Target.GetString(), texture.Value);

            foreach (var value in Floats ?? System.Array.Empty<FloatTargets>())
                material.SetFloat(value.Target.GetString(), value.Value);

            foreach (var vector in Vector4s ?? System.Array.Empty<Vector4Targets>())
                material.SetVector(vector.Target.GetString(), vector.Value);

            foreach (var tint in Tints ?? System.Array.Empty<TintTargets>())
                material.SetColor(tint.Target.GetString(), tint.Value);

            foreach (var feature in Features ?? System.Array.Empty<FeatureTargets>())
            {
                string keyword = feature.Target.GetString();
                if (feature.Value)
                    material.EnableKeyword(keyword);
                else
                    material.DisableKeyword(keyword);
            }
        }
    }
}
