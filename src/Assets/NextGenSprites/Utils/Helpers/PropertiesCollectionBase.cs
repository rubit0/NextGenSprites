// NextGen Sprites (copyright) 2015 Ruben de la Torre, www.studio-delatorre.com

using UnityEngine;
using System.Collections.Generic;

namespace NextGenSprites.PropertiesCollections
{
    /// <summary>
    /// Responsible for handling the Properties Collection and creating the Material cache.
    /// </summary>
    public class PropertiesCollectionBase : MonoBehaviour
    {
        public PropertiesCollection[] PropCollections;
        public Dictionary<string, Material> _cachedMaterials = new Dictionary<string, Material>();

        //Fill the Material Cache
        protected void InitMaterialCache(Material source, Dictionary<string, Material> target)
        {
            //This is a helper Dictionary to properly apply the Collection to the Materials
            Dictionary<string, PropertiesCollection> _propertiesDictionary = new Dictionary<string, PropertiesCollection>();

            //Fill the Dictionary with the Properties Collections Array
            foreach (var item in PropCollections)
            {
                _propertiesDictionary.Add(item.CollectionName, item);
            }

            foreach (var item in _propertiesDictionary)
            {
                var maty = new Material(source);
                maty.name = string.Format("{0} - [{1}]", maty.name, item.Key);
                item.Value.ApplyTo(maty);
                target.Add(item.Key, maty);
            }
        }
    }
}